`timescale 1ns/1ps

module tb_top_led_dimmer;
    reg clk = 1'b0;
    reg rst_n = 1'b0;
    reg btn_up_raw = 1'b0;
    reg btn_down_raw = 1'b0;
    wire led_pwm;
    integer checks = 0;

    always #10 clk = ~clk; // 50 MHz

    top_led_dimmer #(
        .DEBOUNCE_CYCLES(4),
        .PWM_PRESCALE(1)
    ) dut (
        .clk(clk), .rst_n(rst_n),
        .btn_up_raw(btn_up_raw), .btn_down_raw(btn_down_raw),
        .led_pwm(led_pwm)
    );

    task check_level;
        input integer expected;
        begin
            if (dut.level !== expected) begin
                $display("FAIL: expected level %0d, got %0d at %0t", expected, dut.level, $time);
                $fatal(1);
            end
            checks = checks + 1;
        end
    endtask

    task check_pwm;
        input integer expected_high_cycles;
        integer i;
        integer high_cycles;
        begin
            high_cycles = 0;
            // Any 256 consecutive counter values form one complete PWM period.
            for (i = 0; i < 256; i = i + 1) begin
                @(negedge clk);
                if (led_pwm === 1'b1)
                    high_cycles = high_cycles + 1;
                else if (led_pwm !== 1'b0) begin
                    $display("FAIL: unknown PWM output at %0t", $time);
                    $fatal(1);
                end
            end
            if (high_cycles != expected_high_cycles) begin
                $display("FAIL: expected %0d/256 high cycles, got %0d at %0t",
                         expected_high_cycles, high_cycles, $time);
                $fatal(1);
            end
            checks = checks + 1;
        end
    endtask

    task set_button;
        input integer which_button; // 1 = up, 0 = down
        input value;
        begin
            @(negedge clk);
            if (which_button == 1)
                btn_up_raw = value;
            else
                btn_down_raw = value;
        end
    endtask

    task press_button;
        input integer which_button;
        input integer expected_level;
        input integer expected_high_cycles;
        begin
            // Alternating one-cycle edges imitate contact bounce.
            set_button(which_button, 1'b1);
            set_button(which_button, 1'b0);
            set_button(which_button, 1'b1);
            set_button(which_button, 1'b0);
            set_button(which_button, 1'b1);
            repeat (12) @(negedge clk);
            check_level(expected_level);
            // The button remains held throughout the PWM check: no repeat press.
            check_pwm(expected_high_cycles);
            check_level(expected_level);

            set_button(which_button, 1'b0);
            set_button(which_button, 1'b1);
            set_button(which_button, 1'b0);
            repeat (12) @(negedge clk);
            check_level(expected_level);
        end
    endtask

    initial begin
        $dumpfile("sim.vcd");
        $dumpvars(0, tb_top_led_dimmer);

        repeat (3) @(negedge clk);
        rst_n = 1'b1;
        repeat (4) @(negedge clk);
        check_level(2);
        check_pwm(128);

        // A pulse shorter than the debounce interval must be ignored.
        set_button(1, 1'b1);
        set_button(1, 1'b0);
        repeat (12) @(negedge clk);
        check_level(2);

        press_button(1, 3, 192);
        press_button(1, 4, 256);
        press_button(1, 4, 256); // upper limit
        press_button(0, 3, 192);
        press_button(0, 2, 128);
        press_button(0, 1, 64);
        press_button(0, 0, 0);
        press_button(0, 0, 0); // lower limit

        $display("PASS: %0d level/PWM checks", checks);
        $finish;
    end
endmodule
