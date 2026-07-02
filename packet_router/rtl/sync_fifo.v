
module sync_fifo #(
    parameter DEPTH  = 8,
    parameter DWIDTH = 20
)(
    input  wire                clk,
    input  wire                rst_n,

    input  wire                wr_en,
    input  wire                rd_en,

    input  wire [DWIDTH-1:0]   d_in,
    output reg  [DWIDTH-1:0]   d_out,

    output wire                full,
    output wire                empty
);

    localparam PTR_WIDTH = $clog2(DEPTH);

    reg [PTR_WIDTH:0] wr_ptr;
    reg [PTR_WIDTH:0] rd_ptr;

    reg [DWIDTH-1:0] mem [0:DEPTH-1];

    //write
    always @(posedge clk)
    begin
        if (!rst_n)
        begin
            wr_ptr <= 0;
        end
        else if (wr_en && !full)
        begin
            mem[wr_ptr[PTR_WIDTH-1:0]] <= d_in;
            wr_ptr <= wr_ptr + 1'b1;
        end
    end

    //read
    always @(posedge clk)
    begin
        if (!rst_n)
        begin
            rd_ptr <= 0;
            d_out  <= {DWIDTH{1'b0}};
        end
        else if (rd_en && !empty)
        begin
            d_out <= mem[rd_ptr[PTR_WIDTH-1:0]];
            rd_ptr <= rd_ptr + 1'b1;
        end
    end

   //full and empty
    // FIFO empty when pointers are identical
    assign empty = (wr_ptr == rd_ptr);

    assign full =
        ({~wr_ptr[PTR_WIDTH], wr_ptr[PTR_WIDTH-1:0]} == rd_ptr);

endmodule