`timescale 1ns/1ps

module tb_cdc_packet_top;

parameter MAX_PAYLOAD = 7;
parameter FIFO_ADDR_WIDTH = 4;
parameter SYNC_FIFO_DEPTH = 8;



reg tx_clk;
reg rx_clk;

reg tx_rst_n;
reg rx_rst_n;

reg tx_enable;



wire [7:0] gen_pkt_id;
wire [7:0] gen_pkt_len;
wire [15:0] gen_checksum;
wire gen_pkt_done_pulse;



wire [7:0] rx0_pkt_id;
wire [7:0] rx0_pkt_len;
wire [1:0] rx0_pkt_dest;
wire [15:0] rx0_checksum_rcvd;
wire [15:0] rx0_checksum_calc;
wire rx0_pkt_valid_pulse;
wire rx0_pkt_error_pulse;
wire [MAX_PAYLOAD*16-1:0] rx0_payload_flat;


wire [7:0] rx1_pkt_id;
wire [7:0] rx1_pkt_len;
wire [1:0] rx1_pkt_dest;
wire [15:0] rx1_checksum_rcvd;
wire [15:0] rx1_checksum_calc;
wire rx1_pkt_valid_pulse;
wire rx1_pkt_error_pulse;
wire [MAX_PAYLOAD*16-1:0] rx1_payload_flat;



wire [7:0] rx2_pkt_id;
wire [7:0] rx2_pkt_len;
wire [1:0] rx2_pkt_dest;
wire [15:0] rx2_checksum_rcvd;
wire [15:0] rx2_checksum_calc;
wire rx2_pkt_valid_pulse;
wire rx2_pkt_error_pulse;
wire [MAX_PAYLOAD*16-1:0] rx2_payload_flat;



wire [7:0] rx3_pkt_id;
wire [7:0] rx3_pkt_len;
wire [1:0] rx3_pkt_dest;
wire [15:0] rx3_checksum_rcvd;
wire [15:0] rx3_checksum_calc;
wire rx3_pkt_valid_pulse;
wire rx3_pkt_error_pulse;
wire [MAX_PAYLOAD*16-1:0] rx3_payload_flat;



cdc_packet_top #(
    .MAX_PAYLOAD(MAX_PAYLOAD),
    .FIFO_ADDR_WIDTH(FIFO_ADDR_WIDTH),
    .SYNC_FIFO_DEPTH(SYNC_FIFO_DEPTH)
)
dut
(
    .tx_clk(tx_clk),
    .tx_rst_n(tx_rst_n),
    .tx_enable(tx_enable),

    .rx_clk(rx_clk),
    .rx_rst_n(rx_rst_n),

    .gen_pkt_id(gen_pkt_id),
    .gen_pkt_len(gen_pkt_len),
    .gen_checksum(gen_checksum),
    .gen_pkt_done_pulse(gen_pkt_done_pulse),

    .rx0_pkt_id(rx0_pkt_id),
    .rx0_pkt_len(rx0_pkt_len),
    .rx0_pkt_dest(rx0_pkt_dest),
    .rx0_checksum_rcvd(rx0_checksum_rcvd),
    .rx0_checksum_calc(rx0_checksum_calc),
    .rx0_pkt_valid_pulse(rx0_pkt_valid_pulse),
    .rx0_pkt_error_pulse(rx0_pkt_error_pulse),
    .rx0_payload_flat(rx0_payload_flat),

    .rx1_pkt_id(rx1_pkt_id),
    .rx1_pkt_len(rx1_pkt_len),
    .rx1_pkt_dest(rx1_pkt_dest),
    .rx1_checksum_rcvd(rx1_checksum_rcvd),
    .rx1_checksum_calc(rx1_checksum_calc),
    .rx1_pkt_valid_pulse(rx1_pkt_valid_pulse),
    .rx1_pkt_error_pulse(rx1_pkt_error_pulse),
    .rx1_payload_flat(rx1_payload_flat),

    .rx2_pkt_id(rx2_pkt_id),
    .rx2_pkt_len(rx2_pkt_len),
    .rx2_pkt_dest(rx2_pkt_dest),
    .rx2_checksum_rcvd(rx2_checksum_rcvd),
    .rx2_checksum_calc(rx2_checksum_calc),
    .rx2_pkt_valid_pulse(rx2_pkt_valid_pulse),
    .rx2_pkt_error_pulse(rx2_pkt_error_pulse),
    .rx2_payload_flat(rx2_payload_flat),

    .rx3_pkt_id(rx3_pkt_id),
    .rx3_pkt_len(rx3_pkt_len),
    .rx3_pkt_dest(rx3_pkt_dest),
    .rx3_checksum_rcvd(rx3_checksum_rcvd),
    .rx3_checksum_calc(rx3_checksum_calc),
    .rx3_pkt_valid_pulse(rx3_pkt_valid_pulse),
    .rx3_pkt_error_pulse(rx3_pkt_error_pulse),
    .rx3_payload_flat(rx3_payload_flat)
);



initial tx_clk = 0;
always #5 tx_clk = ~tx_clk;      //100 MHz

initial rx_clk = 0;
always #7 rx_clk = ~rx_clk;      //71 MHz



initial
begin

    tx_rst_n = 0;
    rx_rst_n = 0;
    tx_enable = 0;

    #50;

    tx_rst_n = 1;
    rx_rst_n = 1;

    #20;

    tx_enable = 1;

    #5000;

    $finish;

end



always @(posedge tx_clk)
begin
    if(gen_pkt_done_pulse)
    begin
        $display("[%0t] TX Packet Generated : ID=%0d LEN=%0d CHKSUM=%h",
                  $time,
                  gen_pkt_id,
                  gen_pkt_len,
                  gen_checksum);
    end
end



always @(posedge rx_clk)
if(rx0_pkt_valid_pulse)
begin
    $display("[%0t] RX0 Packet : ID=%0d DEST=%0d LEN=%0d",
        $time,
        rx0_pkt_id,
        rx0_pkt_dest,
        rx0_pkt_len);
end

always @(posedge rx_clk)
if(rx1_pkt_valid_pulse)
begin
    $display("[%0t] RX1 Packet : ID=%0d DEST=%0d LEN=%0d",
        $time,
        rx1_pkt_id,
        rx1_pkt_dest,
        rx1_pkt_len);
end

always @(posedge rx_clk)
if(rx2_pkt_valid_pulse)
begin
    $display("[%0t] RX2 Packet : ID=%0d DEST=%0d LEN=%0d",
        $time,
        rx2_pkt_id,
        rx2_pkt_dest,
        rx2_pkt_len);
end

always @(posedge rx_clk)
if(rx3_pkt_valid_pulse)
begin
    $display("[%0t] RX3 Packet : ID=%0d DEST=%0d LEN=%0d",
        $time,
        rx3_pkt_id,
        rx3_pkt_dest,
        rx3_pkt_len);
end

always @(posedge rx_clk)
begin

    if(rx0_pkt_error_pulse)
        $display("[%0t] RX0 CHECKSUM ERROR",$time);

    if(rx1_pkt_error_pulse)
        $display("[%0t] RX1 CHECKSUM ERROR",$time);

    if(rx2_pkt_error_pulse)
        $display("[%0t] RX2 CHECKSUM ERROR",$time);

    if(rx3_pkt_error_pulse)
        $display("[%0t] RX3 CHECKSUM ERROR",$time);

end

endmodule