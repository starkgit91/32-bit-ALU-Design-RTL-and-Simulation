module alu #(
    parameter N = 8   // set N=4 or N=8
)(
    input  [N-1:0] A,
    input  [N-1:0] B,
    input          Cin,
    input  [4:0]   ALUop,

    output reg [N-1:0] Result,
    output Zero,
    output Carry,
    output Overflow,
    output Negative
);

    // -------------------------
    // Common wires
    // -------------------------
    wire sub;
    wire [N-1:0] B_mod;
    wire [N:0] sum;

    assign sub = (ALUop == 5'b00001) || (ALUop == 5'b00011); // SUB, SBC

    assign B_mod = sub ? ~B : B;

    assign sum = A + B_mod + (sub ? 1'b1 : Cin);

    assign Carry = sum[N];
    assign Overflow = (A[N-1] ^ B_mod[N-1]) & (A[N-1] ^ sum[N-1]);
    assign Negative = sum[N-1];
    assign Zero = (Result == 0);

    // -------------------------
    // ALU Operations
    // -------------------------
    always @(*) begin
        case (ALUop)

            // Arithmetic
            5'b00000: Result = A + B;                     // ADD
            5'b00001: Result = A - B;                     // SUB
            5'b00010: Result = A + B + Cin;               // ADC
            5'b00011: Result = A - B - (~Cin);            // SBC
            5'b00100: Result = A + 1;                     // INC
            5'b00101: Result = A - 1;                     // DEC

            // Logical
            5'b00110: Result = A & B;                     // AND
            5'b00111: Result = A | B;                     // OR
            5'b01000: Result = A ^ B;                     // XOR
            5'b01001: Result = ~A;                        // NOT
            5'b01010: Result = ~(A | B);                  // NOR
            5'b01011: Result = ~(A & B);                  // NAND

            // Comparison
            5'b01100: Result = {{(N-1){1'b0}}, (sum[N-1] ^ Overflow)}; // SLT
            5'b01101: Result = (A < B) ? 1 : 0;          // SLTU
            5'b01110: Result = (A == B) ? 1 : 0;         // EQ
            5'b01111: Result = (A != B) ? 1 : 0;         // NE

            // Shift
            5'b10000: Result = A << 1;                   // SLL
            5'b10001: Result = A >> 1;                   // SRL
            5'b10010: Result = $signed(A) >>> 1;         // SRA

            // Move / misc
            5'b10011: Result = A;                        // PASS A
            5'b10100: Result = B;                        // PASS B
            5'b10101: Result = 0;                        // ZERO

            // Multiply / Divide
            5'b10110: Result = A * B;                    // MUL (truncated)
            5'b10111: Result = (B != 0) ? A / B : 0;     // DIV

            // Extra
            5'b11000: Result = (A < B) ? A : B;          // MIN
            5'b11001: Result = (A > B) ? A : B;          // MAX
            5'b11010: Result = (A[N-1]) ? -A : A;        // ABS

            default: Result = 0;
        endcase
    end

endmodule

