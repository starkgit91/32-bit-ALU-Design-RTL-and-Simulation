
`timescale 1ns/1ps

module tb_alu;

    parameter N = 8;

    reg  [N-1:0] A, B;
    reg          Cin;
    reg  [4:0]   ALUop;

    wire [N-1:0] Result;
    wire Zero, Carry, Overflow, Negative;

    // Instantiate ALU
    alu #(N) uut (
        .A(A),
        .B(B),
        .Cin(Cin),
        .ALUop(ALUop),
        .Result(Result),
        .Zero(Zero),
        .Carry(Carry),
        .Overflow(Overflow),
        .Negative(Negative)
    );
    //we have to make a vcd file
initial begin
    $dumpfile("alu.vcd");
    $dumpvars(0,tb_alu);
end
    // Task for testing
    task apply_test;
        input [N-1:0] a_in, b_in;
        input cin_in;
        input [4:0] op;
        begin
            A = a_in;
            B = b_in;
            Cin = cin_in;
            ALUop = op;
            #10;
            $display("Time=%0t | A=%0d B=%0d Cin=%0d | OP=%b | Result=%0d | Z=%b C=%b V=%b N=%b",
                      $time, A, B, Cin, ALUop, Result, Zero, Carry, Overflow, Negative);
        end
    endtask

    initial begin
        $display("===== ALU TEST START =====");

        // Arithmetic
        apply_test(5, 3, 0, 5'b00000); // ADD
        apply_test(5, 3, 0, 5'b00001); // SUB
        apply_test(5, 3, 1, 5'b00010); // ADC
        apply_test(5, 3, 1, 5'b00011); // SBC
        apply_test(5, 0, 0, 5'b00100); // INC
        apply_test(5, 0, 0, 5'b00101); // DEC

        // Logical
        apply_test(6, 3, 0, 5'b00110); // AND
        apply_test(6, 3, 0, 5'b00111); // OR
        apply_test(6, 3, 0, 5'b01000); // XOR
        apply_test(6, 0, 0, 5'b01001); // NOT
        apply_test(6, 3, 0, 5'b01010); // NOR
        apply_test(6, 3, 0, 5'b01011); // NAND

        // Comparison
        apply_test(2, 5, 0, 5'b01100); // SLT
        apply_test(2, 5, 0, 5'b01101); // SLTU
        apply_test(5, 5, 0, 5'b01110); // EQ
        apply_test(5, 3, 0, 5'b01111); // NE

        // Shift
        apply_test(4, 0, 0, 5'b10000); // SLL
        apply_test(4, 0, 0, 5'b10001); // SRL
        apply_test(8, 0, 0, 5'b10010); // SRA

        // Move
        apply_test(7, 2, 0, 5'b10011); // PASS A
        apply_test(7, 2, 0, 5'b10100); // PASS B
        apply_test(7, 2, 0, 5'b10101); // ZERO

        // MUL / DIV
        apply_test(4, 3, 0, 5'b10110); // MUL
        apply_test(8, 2, 0, 5'b10111); // DIV

        // Extra
        apply_test(2, 5, 0, 5'b11000); // MIN
        apply_test(2, 5, 0, 5'b11001); // MAX
        apply_test(8, 0, 0, 5'b11010); // ABS

        $display("===== ALU TEST END =====");
        $finish;
    end

endmodule
