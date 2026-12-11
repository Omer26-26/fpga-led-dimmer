module pwm_led #(
    parameter integer PWM_PRESCALE = 256
)(
    input  wire       clk,
    input  wire       rst_n,
    input  wire [8:0] duty,
    output wire       led_out
);
    localparam integer DIV_WIDTH = (PWM_PRESCALE > 1) ? $clog2(PWM_PRESCALE) : 1;

    reg [DIV_WIDTH-1:0] divider;
    reg [7:0] pwm_count;

    // A clock enable keeps all logic in the original clock domain.
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            divider   <= {DIV_WIDTH{1'b0}};
            pwm_count <= 8'd0;
        end else if (divider == PWM_PRESCALE - 1) begin
            divider   <= {DIV_WIDTH{1'b0}};
            pwm_count <= pwm_count + 1'b1;
        end else begin
            divider <= divider + 1'b1;
        end
    end

    // Nine duty bits allow 256/256 (exactly 100%) as well as 0/256.
    assign led_out = ({1'b0, pwm_count} < duty);
endmodule
