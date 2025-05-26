module fir_filter #(
    parameter N = 4,                // Number of taps
    parameter DATA_WIDTH = 8       // Bit width of input/output
)(
    input clk,
    input reset,
    input signed [DATA_WIDTH-1:0] data_in,
    output reg signed [DATA_WIDTH-1:0] data_out
);

    // Coefficients (example low-pass FIR coefficients)
    reg signed [DATA_WIDTH-1:0] coeff [0:N-1];
    initial begin
        coeff[0] = 8'd1;
        coeff[1] = 8'd2;
        coeff[2] = 8'd2;
        coeff[3] = 8'd1;
    end

    // Shift register for input samples
    reg signed [DATA_WIDTH-1:0] shift_reg [0:N-1];

    integer i;
    reg signed [15:0] acc;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            for (i=0; i<N; i=i+1)
                shift_reg[i] <= 0;
            data_out <= 0;
        end else begin
            // Shift samples
            for (i=N-1; i>0; i=i-1)
                shift_reg[i] <= shift_reg[i-1];
            shift_reg[0] <= data_in;

            // FIR calculation (convolution)
            acc = 0;
            for (i=0; i<N; i=i+1)
                acc = acc + shift_reg[i] * coeff[i];

            // Output truncated or scaled result
            data_out <= acc[15:8];  // Take upper 8 bits
        end
    end

endmodule

