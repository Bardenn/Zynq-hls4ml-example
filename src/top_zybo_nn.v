module top_zybo_nn (
    input  wire       clk,
    input  wire [1:0] sw,
    output reg  [0:0] led = 1'b0
);

    // reset for the first four cycles.
    reg [3:0] startup = 4'b1111;
    always @(posedge clk)
        startup <= {startup[2:0], 1'b0};

    // metastable fix.
    (* ASYNC_REG = "TRUE" *) reg [1:0] sw_meta = 2'b00;
    (* ASYNC_REG = "TRUE" *) reg [1:0] sw_sync = 2'b00;
    always @(posedge clk) begin
        sw_meta <= sw;
        sw_sync <= sw_meta;
    end

    // Wiring for input and output around nn.
    wire [7:0] a = sw_sync[0] ? 8'h10 : 8'h00;
    wire [7:0] b = sw_sync[1] ? 8'h10 : 8'h00;
    wire [7:0] result;
    wire       result_valid;

    // use the HLS4ML model!
    xor_nn network (
        .ap_clk            (clk),
        .ap_rst            (startup[3]),
        .ap_start          (~startup[3]),
        .ap_done           (),
        .ap_idle           (),
        .ap_ready          (),
        .bits_ap_vld       (1'b1),
        .bits              ({b, a}),
        .layer4_out        (result),
        .layer4_out_ap_vld (result_valid)
    );

    // LED control.
    always @(posedge clk) begin
        if (startup[3])
            led[0] <= 1'b0;
        else if (result_valid)
            led[0] <= (result == 8'h10);
    end
endmodule
