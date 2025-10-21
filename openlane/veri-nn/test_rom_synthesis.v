// Test module to compare synthesis results between register array and case-based ROM

// Original register-based approach (what you currently have)
module test_register_memory (
    input wire [7:0] address,
    output reg signed [31:0] data_out
);
    reg signed [31:0] memory [0:255];  // 256 x 32-bit

    always @(address) begin
        data_out = memory[address];
    end
endmodule

// New case-based ROM approach
module test_case_rom (
    input wire [7:0] address,
    output reg signed [31:0] data_out
);
    always @(*) begin
        case (address)
            8'h00: data_out = 32'sh12345678;
            8'h01: data_out = 32'shABCDEF00;
            8'h02: data_out = 32'sh00000001;
            8'h03: data_out = 32'shFFFFFFFF;
            // ... (256 entries total)
            8'hFC: data_out = 32'sh11111111;
            8'hFD: data_out = 32'sh22222222;
            8'hFE: data_out = 32'sh33333333;
            8'hFF: data_out = 32'sh44444444;
            default: data_out = 32'sh0;
        endcase
    end
endmodule
