
module async_fifo #(
    parameter DATA_WIDTH = 20,
    parameter ADDR_WIDTH = 4                // FIFO depth = 2**ADDR_WIDTH
) (
    //write clk1
    input  wire                   wr_clk,
    input  wire                   wr_rst_n,
    input  wire                   wr_en,
    input  wire [DATA_WIDTH-1:0]  wr_data,
    output reg                    full,
    output wire [ADDR_WIDTH:0]    wr_count,   
    
    //read clk2
    input  wire                   rd_clk,
    input  wire                   rd_rst_n,
    input  wire                   rd_en,
    output reg  [DATA_WIDTH-1:0]  rd_data,
    output reg                    empty
);

    localparam DEPTH = (1 << ADDR_WIDTH);
    
    //dp mem
    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];
    
    //bin and gray pointer

    reg  [ADDR_WIDTH:0] wr_bin, wr_gray;
    reg  [ADDR_WIDTH:0] rd_bin, rd_gray;
    
    //2ff sync
    reg [ADDR_WIDTH:0] rd_gray_sync1, rd_gray_sync2;   // rd_gray  -> wr_clk domain
    reg [ADDR_WIDTH:0] wr_gray_sync1, wr_gray_sync2;   // wr_gray  -> rd_clk domain

   
    wire [ADDR_WIDTH:0] wr_bin_next, wr_gray_next;
    wire [ADDR_WIDTH:0] rd_bin_next, rd_gray_next;
    wire                 full_next, empty_next;

    //write
    assign wr_bin_next  = wr_bin + (wr_en & ~full);
    assign wr_gray_next = (wr_bin_next >> 1) ^ wr_bin_next;

    
    assign full_next = (wr_gray_next == {~rd_gray_sync2[ADDR_WIDTH:ADDR_WIDTH-1],
                                           rd_gray_sync2[ADDR_WIDTH-2:0]});

    always @(posedge wr_clk or negedge wr_rst_n) begin
        if (!wr_rst_n) begin
            wr_bin  <= {(ADDR_WIDTH+1){1'b0}};
            wr_gray <= {(ADDR_WIDTH+1){1'b0}};
            full    <= 1'b0;
        end else begin
            wr_bin  <= wr_bin_next;
            wr_gray <= wr_gray_next;
            full    <= full_next;
        end
    end

    always @(posedge wr_clk) begin
        if (wr_en & ~full)
            mem[wr_bin[ADDR_WIDTH-1:0]] <= wr_data;
    end
    
    //read pointer synchronization
    always @(posedge wr_clk or negedge wr_rst_n) begin
        if (!wr_rst_n) begin
            rd_gray_sync1 <= {(ADDR_WIDTH+1){1'b0}};
            rd_gray_sync2 <= {(ADDR_WIDTH+1){1'b0}};
        end else begin
            rd_gray_sync1 <= rd_gray;
            rd_gray_sync2 <= rd_gray_sync1;
        end
    end

    assign wr_count = wr_bin - rd_bin;   

    //read
    assign rd_bin_next  = rd_bin + (rd_en & ~empty);
    assign rd_gray_next = (rd_bin_next >> 1) ^ rd_bin_next;

    
    assign empty_next = (rd_gray_next == wr_gray_sync2);

    always @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n) begin
            rd_bin  <= {(ADDR_WIDTH+1){1'b0}};
            rd_gray <= {(ADDR_WIDTH+1){1'b0}};
            empty   <= 1'b1;
        end else begin
            rd_bin  <= rd_bin_next;
            rd_gray <= rd_gray_next;
            empty   <= empty_next;
        end
    end

    always @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n)
            rd_data <= {DATA_WIDTH{1'b0}};
        else if (rd_en & ~empty)
            rd_data <= mem[rd_bin[ADDR_WIDTH-1:0]];
    end

    //  write pinter synchronization
    always @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n) begin
            wr_gray_sync1 <= {(ADDR_WIDTH+1){1'b0}};
            wr_gray_sync2 <= {(ADDR_WIDTH+1){1'b0}};
        end else begin
            wr_gray_sync1 <= wr_gray;
            wr_gray_sync2 <= wr_gray_sync1;
        end
    end

endmodule