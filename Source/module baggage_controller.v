module baggage_controller(
    input clk,
    input rst,
    input baggage_detect,
    input conveyor_done,
    input scan_done,
    input destination,

    output reg conveyor_run,
    output reg scanner_enable,
    output reg belt_a,
    output reg belt_b,
    output reg complete
);

parameter IDLE     = 3'b000;
parameter DETECT   = 3'b001;
parameter CONVEY   = 3'b010;
parameter SCAN     = 3'b011;
parameter CLASSIFY = 3'b100;
parameter SORT_A   = 3'b101;
parameter SORT_B   = 3'b110;
parameter COMPLETE = 3'b111;

parameter LED_TIME = 100000000;

reg [2:0] state, next_state;

reg [26:0] timer_conveyor;
reg [26:0] timer_scanner;
reg [26:0] timer_a;
reg [26:0] timer_b;
reg [26:0] timer_complete;

reg conveyor_active;
reg scanner_active;
reg belt_a_active;
reg belt_b_active;
reg complete_active;

// State register
always @(posedge clk or posedge rst)
begin
    if (rst)
        state <= IDLE;
    else
        state <= next_state;
end

// Next state logic
always @(*)
begin
    next_state = state;

    case(state)

        IDLE:
            if (baggage_detect)
                next_state = DETECT;

        DETECT:
            next_state = CONVEY;

        CONVEY:
            if (conveyor_done)
                next_state = SCAN;

        SCAN:
            if (scan_done)
                next_state = CLASSIFY;

        CLASSIFY:
            if (destination == 0)
                next_state = SORT_A;
            else
                next_state = SORT_B;

        SORT_A:
            next_state = COMPLETE;

        SORT_B:
            next_state = COMPLETE;

        COMPLETE:
            next_state = IDLE;

        default:
            next_state = IDLE;

    endcase
end

// Independent LED timers and output logic
always @(posedge clk or posedge rst)
begin
    if (rst)
    begin
        conveyor_run <= 0;
        scanner_enable <= 0;
        belt_a <= 0;
        belt_b <= 0;
        complete <= 0;

        conveyor_active <= 0;
        scanner_active <= 0;
        belt_a_active <= 0;
        belt_b_active <= 0;
        complete_active <= 0;

        timer_conveyor <= 0;
        timer_scanner <= 0;
        timer_a <= 0;
        timer_b <= 0;
        timer_complete <= 0;
    end
    else
    begin

        // Conveyor LED
        if (next_state == CONVEY && state != CONVEY)
        begin
            conveyor_active <= 1;
            timer_conveyor <= 0;
        end
        else if (conveyor_active)
        begin
            if (timer_conveyor < LED_TIME - 1)
                timer_conveyor <= timer_conveyor + 1;
            else
            begin
                conveyor_active <= 0;
                conveyor_run <= 0;
            end
        end

        // Scanner LED
        if (next_state == SCAN && state != SCAN)
        begin
            scanner_active <= 1;
            timer_scanner <= 0;
        end
        else if (scanner_active)
        begin
            if (timer_scanner < LED_TIME - 1)
                timer_scanner <= timer_scanner + 1;
            else
            begin
                scanner_active <= 0;
                scanner_enable <= 0;
            end
        end

        // Belt A LED
        if (next_state == SORT_A && state != SORT_A)
        begin
            belt_a_active <= 1;
            timer_a <= 0;
        end
        else if (belt_a_active)
        begin
            if (timer_a < LED_TIME - 1)
                timer_a <= timer_a + 1;
            else
            begin
                belt_a_active <= 0;
                belt_a <= 0;
            end
        end

        // Belt B LED
        if (next_state == SORT_B && state != SORT_B)
        begin
            belt_b_active <= 1;
            timer_b <= 0;
        end
        else if (belt_b_active)
        begin
            if (timer_b < LED_TIME - 1)
                timer_b <= timer_b + 1;
            else
            begin
                belt_b_active <= 0;
                belt_b <= 0;
            end
        end

        // Completion LED
        if (next_state == COMPLETE && state != COMPLETE)
        begin
            complete_active <= 1;
            timer_complete <= 0;
        end
        else if (complete_active)
        begin
            if (timer_complete < LED_TIME - 1)
                timer_complete <= timer_complete + 1;
            else
            begin
                complete_active <= 0;
                complete <= 0;
            end
        end

        conveyor_run <= conveyor_active ||
                        (next_state == CONVEY && state != CONVEY);

        scanner_enable <= scanner_active ||
                         (next_state == SCAN && state != SCAN);

        belt_a <= belt_a_active ||
                  (next_state == SORT_A && state != SORT_A);

        belt_b <= belt_b_active ||
                  (next_state == SORT_B && state != SORT_B);

        complete <= complete_active ||
                    (next_state == COMPLETE && state != COMPLETE);

    end
end

endmodule
