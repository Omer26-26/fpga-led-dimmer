# Example for a board with a 50 MHz input clock.
# Replace each placeholder with a real package pin for your FPGA board.
create_clock -name sys_clk -period 20.000 [get_ports clk]

# set_property PACKAGE_PIN <CLK_PIN>      [get_ports clk]
# set_property PACKAGE_PIN <RESET_PIN>    [get_ports rst_n]
# set_property PACKAGE_PIN <UP_BTN_PIN>   [get_ports btn_up_raw]
# set_property PACKAGE_PIN <DOWN_BTN_PIN> [get_ports btn_down_raw]
# set_property PACKAGE_PIN <LED_PIN>      [get_ports led_pwm]
# set_property IOSTANDARD LVCMOS33 [get_ports {clk rst_n btn_up_raw btn_down_raw led_pwm}]
