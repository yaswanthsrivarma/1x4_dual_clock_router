
module packet_generator #(
    parameter MAX_PAYLOAD = 7
)(
    input  wire        clk,
    input  wire        rst_n,
    input  wire        enable,

    input  wire        fifo_full,
    output reg         fifo_wr_en,
    output reg [19:0]  fifo_wr_data,

    output reg [7:0]   gen_pkt_id,
    output reg [7:0]   gen_pkt_len,
    output reg [1:0]   gen_pkt_dest,
    output reg [15:0]  gen_checksum,
    output reg         gen_pkt_done_pulse
);

localparam S_IDLE    = 0;
localparam S_HDR     = 1;
localparam S_PAYLOAD = 2;
localparam S_TRAILER = 3;
localparam S_GAP     = 4;

reg [2:0] state;

reg [7:0] pkt_id;
reg [3:0] pkt_len;
reg [1:0] pkt_dest;

reg [3:0] word_idx;

reg [15:0] checksum_acc;
reg [15:0] lfsr;

reg [3:0] gap_cnt;

wire lfsr_fb;

assign lfsr_fb = lfsr[15]^lfsr[13]^lfsr[12]^lfsr[10];

wire grant;

assign grant = fifo_wr_en;


always @(*)
begin

    fifo_wr_en   = 1'b0;
    fifo_wr_data = 20'd0;

    case(state)
    
    //header
    S_HDR:
    begin
        fifo_wr_en   = ~fifo_full;
        fifo_wr_data = {
            1'b1,
            1'b0,
            pkt_id,
            {4'b0000,pkt_len},
            pkt_dest
        };
    end

    //payload
    S_PAYLOAD:
    begin
        fifo_wr_en   = ~fifo_full;
        fifo_wr_data = {
            1'b0,
            1'b0,
            lfsr,
            2'b00
        };
    end

    //trailer
    S_TRAILER:
    begin
        fifo_wr_en   = ~fifo_full;
        fifo_wr_data = {
            1'b0,
            1'b1,
            checksum_acc,
            2'b00
        };
    end

    default:
    begin
        fifo_wr_en   = 0;
        fifo_wr_data = 20'd0;
    end

    endcase

end

//sequential
always @(posedge clk or negedge rst_n)
begin

    if(!rst_n)
    begin

        state <= S_IDLE;

        pkt_id   <= 0;
        pkt_len  <= 1;
        pkt_dest <= 0;

        word_idx <= 0;

        checksum_acc <= 0;

        lfsr <= 16'hACE1;

        gap_cnt <= 0;

        gen_pkt_id <= 0;
        gen_pkt_len <= 0;
        gen_pkt_dest <= 0;
        gen_checksum <= 0;

        gen_pkt_done_pulse <= 0;

    end

    else
    begin

        gen_pkt_done_pulse <= 0;

        case(state)

        S_IDLE:
        begin

            if(enable)
            begin

                pkt_len <= (lfsr[2:0]==0) ? 1 : lfsr[2:0];

                // Random destination (0-3)
                pkt_dest <= lfsr[4:3];

                checksum_acc <= 0;

                word_idx <= 0;

                state <= S_HDR;

            end

        end

        //header
        S_HDR:
        
        begin

            if(grant)
            begin

                checksum_acc <= checksum_acc +
                                pkt_id +
                                {4'b0000,pkt_len};

                state <= S_PAYLOAD;

            end

        end
        
        //payload
        S_PAYLOAD:
        
        begin

            if(grant)
            begin

                checksum_acc <= checksum_acc + lfsr;

                lfsr <= {lfsr[14:0],lfsr_fb};

                if(word_idx+1 >= pkt_len)
                    state <= S_TRAILER;

                word_idx <= word_idx + 1;

            end

        end

        //trailer
        S_TRAILER:
        begin

            if(grant)
            begin

                gen_pkt_id <= pkt_id;
                gen_pkt_len <= pkt_len;
                gen_pkt_dest <= pkt_dest;
                gen_checksum <= checksum_acc;

                gen_pkt_done_pulse <= 1'b1;

                pkt_id <= pkt_id + 1;

                gap_cnt <= 2;

                state <= S_GAP;

            end

        end

        S_GAP:
        
        begin

            if(gap_cnt==0)
                state <= S_IDLE;
            else
                gap_cnt <= gap_cnt - 1;

        end

        endcase

    end

end

endmodule