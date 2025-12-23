// =============================================================================
// FULLY AUTOMATED CAR PARKING SYSTEM WITH SLOT COUNTER
// =============================================================================

`timescale 1ns/1ns

module parking_system(
    input clk,              // System clock
    input reset,            // Active high reset
    input entry_sensor,     // Sensor detects car at entry (pulse)
    input exit_sensor,      // Sensor detects car at exit (pulse)
    output reg entry_gate,  // Entry gate control (1=open, 0=closed)
    output reg exit_gate,   // Exit gate control (1=open, 0=closed)
    output reg [3:0] slots_available,  // Number of available slots (0-10)
    output parking_full     // Flag when parking is full
);

    parameter TOTAL_SLOTS = 10;
    parameter GATE_OPEN_TIME = 3;  // Clock cycles gate stays open
    
    reg [3:0] gate_timer;
    reg entry_processing;
    reg exit_processing;
    reg entry_sensor_prev;
    reg exit_sensor_prev;
    wire entry_pulse;
    wire exit_pulse;
    
    assign entry_pulse = entry_sensor & ~entry_sensor_prev;
    assign exit_pulse = exit_sensor & ~exit_sensor_prev;
    assign parking_full = (slots_available == 0);
    
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            slots_available <= TOTAL_SLOTS;
            entry_gate <= 0;
            exit_gate <= 0;
            gate_timer <= 0;
            entry_processing <= 0;
            exit_processing <= 0;
            entry_sensor_prev <= 0;
            exit_sensor_prev <= 0;
        end
        else begin
            entry_sensor_prev <= entry_sensor;
            exit_sensor_prev <= exit_sensor;
            
            // Entry Logic
            if (entry_pulse && !parking_full && !entry_processing) begin
                entry_gate <= 1;
                entry_processing <= 1;
                gate_timer <= GATE_OPEN_TIME;
                slots_available <= slots_available - 1;
            end
            else if (entry_processing) begin
                if (gate_timer > 0) begin
                    gate_timer <= gate_timer - 1;
                end
                else begin
                    entry_gate <= 0;
                    entry_processing <= 0;
                end
            end
            
            // Exit Logic
            if (exit_pulse && (slots_available < TOTAL_SLOTS) && !exit_processing) begin
                exit_gate <= 1;
                exit_processing <= 1;
                gate_timer <= GATE_OPEN_TIME;
                slots_available <= slots_available + 1;
            end
            else if (exit_processing) begin
                if (gate_timer > 0) begin
                    gate_timer <= gate_timer - 1;
                end
                else begin
                    exit_gate <= 0;
                    exit_processing <= 0;
                end
            end
        end
    end

endmodule