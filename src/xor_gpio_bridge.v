module xor_gpio_bridge (
    input  wire       clk,
    input  wire       rst,
    input  wire [2:0] command,
    output reg  [1:0] status
);
    
    reg accepted_toggle;
    wire start = (command[2] != accepted_toggle);
    wire ready;
    wire result_valid;
    wire [7:0] result;

    // The core uses ap_fixed<8,4>, so 1.0 is encoded as 0x10.
    wire [7:0] a = command[0] ? 8'h10 : 8'h00;
    wire [7:0] b = command[1] ? 8'h10 : 8'h00;

    xor_nn network (
        .ap_clk            (clk),
        .ap_rst            (rst),
        .ap_start          (start),
        .ap_ready          (ready),
        .ap_done           (),
        .ap_idle           (),
        .bits_ap_vld       (1'b1),
        .bits              ({b, a}),
        .layer4_out        (result),
        .layer4_out_ap_vld (result_valid)
    );

    always @(posedge clk) begin
        if (rst) begin
            accepted_toggle <= 1'b0;
            status <= 2'b00;
        end else begin
            if (start && ready)
                accepted_toggle <= command[2];

            // Firmware holds command steady until status[1] echoes its toggle.
            if (result_valid)
                status <= {command[2], (result == 8'h10)};
        end
    end
endmodule
