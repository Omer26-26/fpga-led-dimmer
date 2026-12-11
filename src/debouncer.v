module debouncer #(
    parameter integer CLK_CYCLES = 500_000
)(
    input  wire clk,
    input  wire rst_n,
    input  wire noisy_btn,
    output reg  clean_state
);
    localparam integer CNT_WIDTH = (CLK_CYCLES > 1) ? $clog2(CLK_CYCLES) : 1;

    // Synchronize the asynchronous button before testing its stability.
    (* ASYNC_REG = "TRUE" *) reg sync_0;
    (* ASYNC_REG = "TRUE" *) reg sync_1;
    reg [CNT_WIDTH-1:0] count;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sync_0 <= 1'b0;
            sync_1 <= 1'b0;
        end else begin
            sync_0 <= noisy_btn;
            sync_1 <= sync_0;
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            count       <= {CNT_WIDTH{1'b0}};
            clean_state <= 1'b0;
        end else if (sync_1 == clean_state) begin
            count <= {CNT_WIDTH{1'b0}};
        end else if (count == CLK_CYCLES - 1) begin
            clean_state <= sync_1;
            count       <= {CNT_WIDTH{1'b0}};
        end else begin
            count <= count + 1'b1;
        end
    end
endmodule
