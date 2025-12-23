// =============================================================================
// TESTBENCH FOR PARKING SYSTEM
// Tests all major scenarios - Shows initial conditions clearly
// =============================================================================

`timescale 1ns/1ns  // Time in nanoseconds

module parking_tb;
    // Testbench signals
    reg clk;
    reg reset;
    reg entry_sensor;
    reg exit_sensor;
    wire entry_gate;
    wire exit_gate;
    wire [3:0] slots_available;
    wire parking_full;
    
    // Instantiate the parking system
    parking_system uut (
        .clk(clk),
        .reset(reset),
        .entry_sensor(entry_sensor),
        .exit_sensor(exit_sensor),
        .entry_gate(entry_gate),
        .exit_gate(exit_gate),
        .slots_available(slots_available),
        .parking_full(parking_full)
    );
    
    // Clock generation (10ns period = 100MHz)
    always #5 clk = ~clk;
    
    // Test stimulus
    initial begin
        // Initialize VCD dump for waveform viewing
        $dumpfile("parking_system.vcd");
        $dumpvars(0, parking_tb);
        
        // Initialize signals
        clk = 0;
        reset = 1;
        entry_sensor = 0;
        exit_sensor = 0;
        
        // Display header
        $display("=======================================================");
        $display("   PARKING SYSTEM TESTBENCH (Time in ns)");
        $display("=======================================================");
        $display("Time(ns)\tEntry\tExit\tSlots\tE_Gate\tX_Gate\tFull");
        $display("-------------------------------------------------------");
        
        // Show initial conditions (After reset)
        $display("\n--- INITIAL CONDITIONS AFTER RESET ---");
        #1; // Small delay to ensure reset is applied
        $display("%0d ns\t\t%b\t\t%b\t\t%0d\t\t%b\t\t%b\t\t%b", 
                 $time, entry_sensor, exit_sensor, slots_available, 
                 entry_gate, exit_gate, parking_full);
        
        // Release reset and show ready state
        #19 reset = 0;  // Total 20ns from start
        $display("\n--- SYSTEM READY (Reset Released) ---");
        $display("%0d ns\t\t%b\t\t%b\t\t%0d\t\t%b\t\t%b\t\t%b", 
                 $time, entry_sensor, exit_sensor, slots_available, 
                 entry_gate, exit_gate, parking_full);
        
        // ===== TEST 1: Single car entry =====
        $display("\n--- TEST 1: Single Car Entry ---");
        #10; // Wait 10ns
        entry_sensor = 1;
        #10 entry_sensor = 0;
        #50; // Observe gate behavior
        
        // ===== TEST 2: Multiple car entries =====
        $display("\n--- TEST 2: Multiple Car Entries (3 cars) ---");
        repeat(3) begin
            #20;
            entry_sensor = 1;
            #10 entry_sensor = 0;
            #50;
        end
        
        // ===== TEST 3: Car exit =====
        $display("\n--- TEST 3: Single Car Exit ---");
        exit_sensor = 1;
        #10 exit_sensor = 0;
        #50;
        
        // ===== TEST 4: Fill parking lot completely =====
        $display("\n--- TEST 4: Filling Parking Lot ---");
        repeat(7) begin  // We already have 3 cars, so 7 more makes 10
            #20;
            entry_sensor = 1;
            #10 entry_sensor = 0;
            #50;
        end
        
        // ===== TEST 5: Try to enter when full =====
        $display("\n--- TEST 5: Attempt Entry When Full ---");
        #20;
        entry_sensor = 1;
        #10 entry_sensor = 0;
        #50;
        
        // ===== TEST 6: Exit when full, then enter =====
        $display("\n--- TEST 6: Exit When Full, Then Enter ---");
        exit_sensor = 1;
        #10 exit_sensor = 0;
        #50;
        
        entry_sensor = 1;
        #10 entry_sensor = 0;
        #50;
        
        // ===== TEST 7: Multiple exits =====
        $display("\n--- TEST 7: Multiple Exits (5 cars) ---");
        repeat(5) begin
            #20;
            exit_sensor = 1;
            #10 exit_sensor = 0;
            #50;
        end
        
        // ===== TEST 8: Reset test =====
        $display("\n--- TEST 8: System Reset ---");
        #20;
        reset = 1;
        #20;
        reset = 0;
        #50;
        
        // Final status
        $display("\n=======================================================");
        $display("   TEST COMPLETED");
        $display("   Final Available Slots: %0d", slots_available);
        $display("=======================================================");
        
        #100 $finish;
    end
    
    // Monitor to show all important state changes
    initial begin
        // Wait a bit then start monitoring
        #30;
        $monitor("%0d ns\t\t%b\t\t%b\t\t%0d\t\t%b\t\t%b\t\t%b", 
                 $time, entry_sensor, exit_sensor, slots_available, 
                 entry_gate, exit_gate, parking_full);
    end

endmodule