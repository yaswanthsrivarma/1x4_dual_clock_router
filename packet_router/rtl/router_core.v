
// Packet format:
//  bit[19]    : SOP
//  bit[18]    : EOP
//  bit[17:10] : Packet ID
//  bit[9:2]   : Payload Length
//  bit[1:0]   : Destination Port

module router_core
(
    input  wire        clk,
    input  wire        rst_n,

    //input 
    input  wire        in_empty,
    output wire        in_rd_en,
    input  wire [19:0] in_data,

    //sync fifo 0
    input  wire        out0_full,
    output reg         out0_wr_en,
    output reg [19:0]  out0_data,

    //sync fifo 1
    input  wire        out1_full,
    output reg         out1_wr_en,
    output reg [19:0]  out1_data,

    //sync fifo 2
    input  wire        out2_full,
    output reg         out2_wr_en,
    output reg [19:0]  out2_data,

   
    //sync fifo 3   
    input  wire        out3_full,
    output reg         out3_wr_en,
    output reg [19:0]  out3_data
);

localparam IDLE    = 1'b0;
localparam ROUTING = 1'b1;

reg state;
reg rd_valid;
reg [1:0] active_dest;


assign in_rd_en =
    (!in_empty) &&
    (
        (state == IDLE) ||

        ((active_dest == 2'd0) && !out0_full) ||
        ((active_dest == 2'd1) && !out1_full) ||
        ((active_dest == 2'd2) && !out2_full) ||
        ((active_dest == 2'd3) && !out3_full)
    );

always @(posedge clk or negedge rst_n)
begin

    if(!rst_n)
    begin

        state       <= IDLE;
        rd_valid    <= 1'b0;
        active_dest <= 2'd0;

        out0_wr_en <= 1'b0;
        out1_wr_en <= 1'b0;
        out2_wr_en <= 1'b0;
        out3_wr_en <= 1'b0;

        out0_data <= 20'd0;
        out1_data <= 20'd0;
        out2_data <= 20'd0;
        out3_data <= 20'd0;

    end
    else
    begin

        rd_valid <= in_rd_en;

        out0_wr_en <= 1'b0;
        out1_wr_en <= 1'b0;
        out2_wr_en <= 1'b0;
        out3_wr_en <= 1'b0;

        // process received data
        if(rd_valid)
        begin

            case(state)

            IDLE:
            begin

                if(in_data[19])      // SOP
                begin

                    active_dest <= in_data[1:0];

                    // Forward header immediately
                    case(in_data[1:0])

                        2'd0:
                        begin
                            if(!out0_full)
                            begin
                                out0_wr_en <= 1'b1;
                                out0_data  <= in_data;
                            end
                        end

                        2'd1:
                        begin
                            if(!out1_full)
                            begin
                                out1_wr_en <= 1'b1;
                                out1_data  <= in_data;
                            end
                        end

                        2'd2:
                        begin
                            if(!out2_full)
                            begin
                                out2_wr_en <= 1'b1;
                                out2_data  <= in_data;
                            end
                        end

                        2'd3:
                        begin
                            if(!out3_full)
                            begin
                                out3_wr_en <= 1'b1;
                                out3_data  <= in_data;
                            end
                        end

                    endcase

                    if(in_data[18])      //eop set
                        state <= IDLE;
                    else
                        state <= ROUTING;

                end

            end

            
            ROUTING:
            begin

                case(active_dest)

                    2'd0:
                    begin
                        if(!out0_full)
                        begin
                            out0_wr_en <= 1'b1;
                            out0_data  <= in_data;
                        end
                    end

                    2'd1:
                    begin
                        if(!out1_full)
                        begin
                            out1_wr_en <= 1'b1;
                            out1_data  <= in_data;
                        end
                    end

                    2'd2:
                    begin
                        if(!out2_full)
                        begin
                            out2_wr_en <= 1'b1;
                            out2_data  <= in_data;
                        end
                    end

                    2'd3:
                    begin
                        if(!out3_full)
                        begin
                            out3_wr_en <= 1'b1;
                            out3_data  <= in_data;
                        end
                    end

                endcase

              
                if(in_data[18])      
                begin
                    state <= IDLE;
                end

            end

            default:
            begin
                state <= IDLE;
            end

            endcase

        end

    end

end

endmodule