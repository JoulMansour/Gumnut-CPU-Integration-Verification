module adder (
    input   logic   [7:0]   IA,      // 8 bit value input
    input   logic   [7:0]   IB,      // 8 bit value input
    input   logic           cin,     // 1 bit carry in input
    output  logic   [7:0]   IS,      // 8 bit result output
    output  logic 		    cout     // 1 bit carry out flag
);
    /*
    * Add operation -> IA + IB + carry in
    */
    always_comb {cout, IS} = IA + IB + cin;

endmodule 