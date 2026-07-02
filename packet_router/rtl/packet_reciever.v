
module packet_receiver #(
    parameter MAX_PAYLOAD = 7
)(
    input  wire        clk,
    input  wire        rst_n,

    input  wire          fifo_empty,
    output wire           fifo_rd_en,
    input  wire [19:0]    fifo_rd_data,

    //split packet
    output reg  [7:0]           rx_pkt_id,
    output reg  [7:0]           rx_pkt_len,
    output reg 	[1:0] 		rx_pkt_dest,
    output reg  [MAX_PAYLOAD*16-1:0] rx_payload_flat, 
    output reg  [15:0]          rx_checksum_rcvd,
    output reg  [15:0]          rx_checksum_calc,
    output reg                  rx_pkt_valid_pulse,   
    output reg                  rx_pkt_error_pulse    
);

    localparam S_IDLE=0, S_PAYLOAD=1, S_WAIT_TRAILER=2;
    reg [1:0] state;

    reg [3:0]  word_idx;
    reg [15:0] checksum_acc;
    reg        rd_valid;

    assign fifo_rd_en = ~fifo_empty;

    wire        word_sop = fifo_rd_data[19];
    wire        word_eop = fifo_rd_data[18];

    wire [7:0]  hdr_id   = fifo_rd_data[17:10];
    wire [7:0]  hdr_len  = fifo_rd_data[9:2];
    wire [1:0]  hdr_dest = fifo_rd_data[1:0];

    wire [15:0] word_data = fifo_rd_data[17:2];
    
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state              <= S_IDLE;
            word_idx           <= 4'd0;
            checksum_acc       <= 16'd0;
            rd_valid           <= 1'b0;
            rx_pkt_id          <= 8'd0;
            rx_pkt_len         <= 8'd0;
	    rx_pkt_dest	       <= 2'b00;
            rx_checksum_rcvd   <= 16'd0;
            rx_checksum_calc   <= 16'd0;
            rx_pkt_valid_pulse <= 1'b0;
            rx_pkt_error_pulse <= 1'b0;
            rx_payload_flat    <= {(MAX_PAYLOAD*16){1'b0}};
        end else begin
            rd_valid           <= fifo_rd_en;   
            rx_pkt_valid_pulse <= 1'b0;
            rx_pkt_error_pulse <= 1'b0;

            if (rd_valid) begin
                case (state)
                    S_IDLE: begin
                        if (word_sop) begin
                            rx_pkt_id    <= hdr_id;
                            rx_pkt_len   <= hdr_len;
			    rx_pkt_dest  <= hdr_dest;
		            
                            checksum_acc <= hdr_id + hdr_len;
                            word_idx     <= 4'd0;
                            state        <= (hdr_len == 0) ? S_WAIT_TRAILER : S_PAYLOAD;
                        end
                    end

                    S_PAYLOAD: begin
                        if (!word_sop && !word_eop) begin
                            rx_payload_flat[word_idx*16 +: 16] <= word_data;
                            checksum_acc                        <= checksum_acc + word_data;
                            if (word_idx + 4'd1 >= rx_pkt_len[3:0])
                                state <= S_WAIT_TRAILER;
                            word_idx <= word_idx + 4'd1;
                        end
                    end

                    S_WAIT_TRAILER: begin
                        if (word_eop) begin
                            rx_checksum_rcvd <= word_data;
                            rx_checksum_calc <= checksum_acc;
                            if (word_data == checksum_acc)
                                rx_pkt_valid_pulse <= 1'b1;
                            else
                                rx_pkt_error_pulse <= 1'b1;
                            state <= S_IDLE;
                        end
                    end

                    default: state <= S_IDLE;
                endcase
            end
        end
    end

endmodule