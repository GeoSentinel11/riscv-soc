`timescale 1ns/1ps

module tb_data_memory;

    reg clk;
    reg mem_read;
    reg mem_write;
    reg [31:0] address;
    reg [31:0] write_data;

    wire [31:0] read_data;

    integer passed = 0;
    integer failed = 0;

    data_memory uut (
        .clk(clk),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .address(address),
        .write_data(write_data),
        .read_data(read_data)
    );

    // Clock generation
    always #5 clk = ~clk;

    // Write task
    task write_word;
        input [31:0] addr;
        input [31:0] data;
        begin
            @(negedge clk);

            address = addr;
            write_data = data;
            mem_write = 1'b1;

            @(posedge clk);
            #1;

            mem_write = 1'b0;
        end
    endtask

    // Read and compare task
    task check_read;
        input [31:0] addr;
        input [31:0] expected;
        input [255:0] test_name;

        begin
            address = addr;
            mem_read = 1'b1;

            #1;

            if (read_data === expected) begin
                $display("PASS: %0s", test_name);
                passed = passed + 1;
            end
            else begin
                $display(
                    "FAIL: %0s | Expected=%h Actual=%h",
                    test_name, expected, read_data
                );
                failed = failed + 1;
            end
        end
    endtask

    initial begin

        clk = 0;
        mem_read = 0;
        mem_write = 0;
        address = 0;
        write_data = 0;

        // Test 1: Initial memory value
        check_read(32'h00000000, 32'h00000000,
                   "INITIAL MEMORY ZERO");

        // Test 2: Write and read first location
        write_word(32'h00000000, 32'h12345678);
        check_read(32'h00000000, 32'h12345678,
                   "WRITE AND READ ADDRESS 0");

        // Test 3: Write and read second location
        write_word(32'h00000004, 32'hDEADBEEF);
        check_read(32'h00000004, 32'hDEADBEEF,
                   "WRITE AND READ ADDRESS 4");

        // Test 4: Write and read last location
        write_word(32'h000000FC, 32'hCAFEBABE);
        check_read(32'h000000FC, 32'hCAFEBABE,
                   "WRITE AND READ LAST LOCATION");

        // Test 5: Read disabled
        mem_read = 0;
        address = 32'h00000000;
        #1;

        if (read_data === 32'b0) begin
            $display("PASS: READ DISABLED");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: READ DISABLED");
            failed = failed + 1;
        end

        // Test 6: Unaligned read
        check_read(32'h00000002, 32'b0,
                   "UNALIGNED READ");

        // Test 7: Out-of-range read
        check_read(32'h00000100, 32'b0,
                   "OUT OF RANGE READ");

        // Test 8: Invalid write must be ignored
        write_word(32'h00000022, 32'hFFFFFFFF);
        check_read(32'h00000020, 32'b0,
                   "UNALIGNED WRITE IGNORED");

        $display("--------------------------------");
        $display("TOTAL PASSED: %0d", passed);
        $display("TOTAL FAILED: %0d", failed);
        $display("--------------------------------");

        $finish;

    end

endmodule
