
module cdc_packet_top #(
    parameter MAX_PAYLOAD    = 7,
    parameter FIFO_ADDR_WIDTH = 4,
    parameter SYNC_FIFO_DEPTH = 8
)(
    //tx clock
    input  wire tx_clk,
    input  wire tx_rst_n,
    input  wire tx_enable,

    //rx clock
    input  wire rx_clk,
    input  wire rx_rst_n,

    //debugs for pkt generator
    output wire [7:0]  gen_pkt_id,
    output wire [7:0]  gen_pkt_len,
    output wire [15:0] gen_checksum,
    output wire        gen_pkt_done_pulse,

    //rx0 interconnects
    output wire [7:0]  rx0_pkt_id,
    output wire [7:0]  rx0_pkt_len,
    output wire [1:0]  rx0_pkt_dest,
    output wire [15:0] rx0_checksum_rcvd,
    output wire [15:0] rx0_checksum_calc,
    output wire        rx0_pkt_valid_pulse,
    output wire        rx0_pkt_error_pulse,
    output wire [MAX_PAYLOAD*16-1:0] rx0_payload_flat,

    //rx1
    output wire [7:0]  rx1_pkt_id,
    output wire [7:0]  rx1_pkt_len,
    output wire [1:0]  rx1_pkt_dest,
    output wire [15:0] rx1_checksum_rcvd,
    output wire [15:0] rx1_checksum_calc,
    output wire        rx1_pkt_valid_pulse,
    output wire        rx1_pkt_error_pulse,
    output wire [MAX_PAYLOAD*16-1:0] rx1_payload_flat,

    //rx2
    output wire [7:0]  rx2_pkt_id,
    output wire [7:0]  rx2_pkt_len,
    output wire [1:0]  rx2_pkt_dest,
    output wire [15:0] rx2_checksum_rcvd,
    output wire [15:0] rx2_checksum_calc,
    output wire        rx2_pkt_valid_pulse,
    output wire        rx2_pkt_error_pulse,
    output wire [MAX_PAYLOAD*16-1:0] rx2_payload_flat,

    //rx3
    output wire [7:0]  rx3_pkt_id,
    output wire [7:0]  rx3_pkt_len,
    output wire [1:0]  rx3_pkt_dest,
    output wire [15:0] rx3_checksum_rcvd,
    output wire [15:0] rx3_checksum_calc,
    output wire        rx3_pkt_valid_pulse,
    output wire        rx3_pkt_error_pulse,
    output wire [MAX_PAYLOAD*16-1:0] rx3_payload_flat
);

//pkt gen to async fifo

wire        fifo_full;
wire        fifo_wr_en;
wire [19:0] fifo_wr_data;

wire        fifo_empty;
wire        fifo_rd_en;
wire [19:0] fifo_rd_data;
wire [FIFO_ADDR_WIDTH:0] wr_count;



// router core to fifo0 interconnects
wire        out0_full;
wire        out0_empty;
wire        out0_wr_en;
wire        out0_rd_en;
wire [19:0] out0_wr_data;
wire [19:0] out0_rd_data;

// fifo1 
wire        out1_full;
wire        out1_empty;
wire        out1_wr_en;
wire        out1_rd_en;
wire [19:0] out1_wr_data;
wire [19:0] out1_rd_data;

// fifo2
wire        out2_full;
wire        out2_empty;
wire        out2_wr_en;
wire        out2_rd_en;
wire [19:0] out2_wr_data;
wire [19:0] out2_rd_data;

// fifo3
wire        out3_full;
wire        out3_empty;
wire        out3_wr_en;
wire        out3_rd_en;
wire [19:0] out3_wr_data;
wire [19:0] out3_rd_data;


//packet gen
packet_generator #(
    .MAX_PAYLOAD(MAX_PAYLOAD)
)
u_packet_generator
(
    .clk                (tx_clk),
    .rst_n              (tx_rst_n),
    .enable             (tx_enable),

    .fifo_full          (fifo_full),
    .fifo_wr_en         (fifo_wr_en),
    .fifo_wr_data       (fifo_wr_data),

    .gen_pkt_id         (gen_pkt_id),
    .gen_pkt_len        (gen_pkt_len),
    .gen_checksum       (gen_checksum),
    .gen_pkt_done_pulse (gen_pkt_done_pulse)
);


//async fifo
async_fifo #(
    .DATA_WIDTH (20),
    .ADDR_WIDTH (FIFO_ADDR_WIDTH)
)
u_async_fifo
(
    .wr_clk     (tx_clk),
    .wr_rst_n   (tx_rst_n),
    .wr_en      (fifo_wr_en),
    .wr_data    (fifo_wr_data),
    .full       (fifo_full),
    .wr_count   (wr_count),

    .rd_clk     (rx_clk),
    .rd_rst_n   (rx_rst_n),
    .rd_en      (fifo_rd_en),
    .rd_data    (fifo_rd_data),
    .empty      (fifo_empty)
);

//router core

router_core u_router_core
(
    .clk        (rx_clk),
    .rst_n      (rx_rst_n),

    .in_empty   (fifo_empty),
    .in_rd_en   (fifo_rd_en),
    .in_data    (fifo_rd_data),

    .out0_full  (out0_full),
    .out0_wr_en (out0_wr_en),
    .out0_data  (out0_wr_data),

    .out1_full  (out1_full),
    .out1_wr_en (out1_wr_en),
    .out1_data  (out1_wr_data),

    .out2_full  (out2_full),
    .out2_wr_en (out2_wr_en),
    .out2_data  (out2_wr_data),

    .out3_full  (out3_full),
    .out3_wr_en (out3_wr_en),
    .out3_data  (out3_wr_data)
);


//sync fifo0
sync_fifo #(
    .DEPTH (SYNC_FIFO_DEPTH),
    .DWIDTH(20)
)
u_sync_fifo0
(
    .clk    (rx_clk),
    .rst_n  (rx_rst_n),

    .wr_en  (out0_wr_en),
    .rd_en  (out0_rd_en),

    .d_in   (out0_wr_data),
    .d_out  (out0_rd_data),

    .full   (out0_full),
    .empty  (out0_empty)
);


//sync fifo1

sync_fifo #(
    .DEPTH (SYNC_FIFO_DEPTH),
    .DWIDTH(20)
)
u_sync_fifo1
(
    .clk    (rx_clk),
    .rst_n  (rx_rst_n),

    .wr_en  (out1_wr_en),
    .rd_en  (out1_rd_en),

    .d_in   (out1_wr_data),
    .d_out  (out1_rd_data),

    .full   (out1_full),
    .empty  (out1_empty)
);


//sync fifo2

sync_fifo #(
    .DEPTH (SYNC_FIFO_DEPTH),
    .DWIDTH(20)
)
u_sync_fifo2
(
    .clk    (rx_clk),
    .rst_n  (rx_rst_n),

    .wr_en  (out2_wr_en),
    .rd_en  (out2_rd_en),

    .d_in   (out2_wr_data),
    .d_out  (out2_rd_data),

    .full   (out2_full),
    .empty  (out2_empty)
);


//sync fifo3

sync_fifo #(
    .DEPTH (SYNC_FIFO_DEPTH),
    .DWIDTH(20)
)
u_sync_fifo3
(
    .clk    (rx_clk),
    .rst_n  (rx_rst_n),

    .wr_en  (out3_wr_en),
    .rd_en  (out3_rd_en),

    .d_in   (out3_wr_data),
    .d_out  (out3_rd_data),

    .full   (out3_full),
    .empty  (out3_empty)
);

//rx0
packet_receiver #(
    .MAX_PAYLOAD(MAX_PAYLOAD)
)
u_packet_receiver0
(
    .clk                (rx_clk),
    .rst_n              (rx_rst_n),

    .fifo_empty         (out0_empty),
    .fifo_rd_en         (out0_rd_en),
    .fifo_rd_data       (out0_rd_data),

    .rx_pkt_id          (rx0_pkt_id),
    .rx_pkt_len         (rx0_pkt_len),
    .rx_pkt_dest        (rx0_pkt_dest),
    .rx_payload_flat    (rx0_payload_flat),

    .rx_checksum_rcvd   (rx0_checksum_rcvd),
    .rx_checksum_calc   (rx0_checksum_calc),

    .rx_pkt_valid_pulse (rx0_pkt_valid_pulse),
    .rx_pkt_error_pulse (rx0_pkt_error_pulse)
);


//rx1
packet_receiver #(
    .MAX_PAYLOAD(MAX_PAYLOAD)
)
u_packet_receiver1
(
    .clk                (rx_clk),
    .rst_n              (rx_rst_n),

    .fifo_empty         (out1_empty),
    .fifo_rd_en         (out1_rd_en),
    .fifo_rd_data       (out1_rd_data),

    .rx_pkt_id          (rx1_pkt_id),
    .rx_pkt_len         (rx1_pkt_len),
    .rx_pkt_dest        (rx1_pkt_dest),
    .rx_payload_flat    (rx1_payload_flat),

    .rx_checksum_rcvd   (rx1_checksum_rcvd),
    .rx_checksum_calc   (rx1_checksum_calc),

    .rx_pkt_valid_pulse (rx1_pkt_valid_pulse),
    .rx_pkt_error_pulse (rx1_pkt_error_pulse)
);


//rx2
packet_receiver #(
    .MAX_PAYLOAD(MAX_PAYLOAD)
)
u_packet_receiver2
(
    .clk                (rx_clk),
    .rst_n              (rx_rst_n),

    .fifo_empty         (out2_empty),
    .fifo_rd_en         (out2_rd_en),
    .fifo_rd_data       (out2_rd_data),

    .rx_pkt_id          (rx2_pkt_id),
    .rx_pkt_len         (rx2_pkt_len),
    .rx_pkt_dest        (rx2_pkt_dest),
    .rx_payload_flat    (rx2_payload_flat),

    .rx_checksum_rcvd   (rx2_checksum_rcvd),
    .rx_checksum_calc   (rx2_checksum_calc),

    .rx_pkt_valid_pulse (rx2_pkt_valid_pulse),
    .rx_pkt_error_pulse (rx2_pkt_error_pulse)
);


//rx3
packet_receiver #(
    .MAX_PAYLOAD(MAX_PAYLOAD)
)
u_packet_receiver3
(
    .clk                (rx_clk),
    .rst_n              (rx_rst_n),

    .fifo_empty         (out3_empty),
    .fifo_rd_en         (out3_rd_en),
    .fifo_rd_data       (out3_rd_data),

    .rx_pkt_id          (rx3_pkt_id),
    .rx_pkt_len         (rx3_pkt_len),
    .rx_pkt_dest        (rx3_pkt_dest),
    .rx_payload_flat    (rx3_payload_flat),

    .rx_checksum_rcvd   (rx3_checksum_rcvd),
    .rx_checksum_calc   (rx3_checksum_calc),

    .rx_pkt_valid_pulse (rx3_pkt_valid_pulse),
    .rx_pkt_error_pulse (rx3_pkt_error_pulse)
);

endmodule