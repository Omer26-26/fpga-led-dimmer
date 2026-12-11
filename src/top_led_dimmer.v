module top_led_dimmer #(
    parameter integer DEBOUNCE_CYCLES = 500_000,
    parameter integer PWM_PRESCALE = 256
)(
    input  wire clk,
    input  wire rst_n,
    input  wire btn_up_raw,
    input  wire btn_down_raw,
    output wire led_pwm
);
    wire up_clean;
    wire down_clean;
    reg  up_prev;
    reg  down_prev;
    reg  [2:0] level;
    reg  [8:0] duty_value;

    debouncer #(.CLK_CYCLES(DEBOUNCE_CYCLES)) u_deb_up (
        .clk(clk), .rst_n(rst_n), .noisy_btn(btn_up_raw), .clean_state(up_clean)
    );

    debouncer #(.CLK_CYCLES(DEBOUNCE_CYCLES)) u_deb_down (
        .clk(clk), .rst_n(rst_n), .noisy_btn(btn_down_raw), .clean_state(down_clean)
    );

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            up_prev   <= 1'b0;
            down_prev <= 1'b0;
            level     <= 3'd2;
        end else begin
            up_prev   <= up_clean;
            down_prev <= down_clean;

            // Each clean rising edge changes one step. Up wins a simultaneous press.
            if (up_clean && !up_prev && level < 3'd4)
                level <= level + 3'd1;
            else if (down_clean && !down_prev && level > 3'd0)
                level <= level - 3'd1;
        end
    end

    always @(*) begin
        case (level)
            3'd0: duty_value = 9'd0;
            3'd1: duty_value = 9'd64;
            3'd2: duty_value = 9'd128;
            3'd3: duty_value = 9'd192;
            3'd4: duty_value = 9'd256;
            default: duty_value = 9'd128;
        endcase
    end

    pwm_led #(.PWM_PRESCALE(PWM_PRESCALE)) u_pwm (
        .clk(clk), .rst_n(rst_n), .duty(duty_value), .led_out(led_pwm)
    );
endmodule
