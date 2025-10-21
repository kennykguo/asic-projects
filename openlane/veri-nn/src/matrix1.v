module matrix1 (
    input wire [15:0] address,
    output reg signed [31:0] data_out
);
    reg signed [31:0] memory [0:50175];  // 32-bit values

    initial begin
        `ifndef SYNTHESIS
            $readmemh("mem/matrix1.mif", memory);
        `endif
    end

    always @(address) begin
        data_out = memory[address];
    end
endmodule