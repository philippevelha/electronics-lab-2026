-----------------------------------------------------------------------
-- LAB 2: Multi-Gate Parking Controller System
------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;   

-- entity from section 3.1 of the task description
entity Parking_Controller is
    generic (
        PARKING_CAPACITY : integer := 7
    );
    port (
        -- Clock and Reset
        clk              : in  std_logic;
        nrst             : in  std_logic;
        
        -- Entry Gate 1 Sensors
        sensor_A_Gin1    : in  std_logic;  -- Before barrier
        sensor_B_Gin1    : in  std_logic;  -- After barrier
        
        -- Entry Gate 2 Sensors
        sensor_A_Gin2    : in  std_logic;
        sensor_B_Gin2    : in  std_logic;
        
        -- Exit Gate 1 Sensors
        sensor_A_Gout1   : in  std_logic;
        sensor_B_Gout1   : in  std_logic;
        
        -- Exit Gate 2 Sensors
        sensor_A_Gout2   : in  std_logic;
        sensor_B_Gout2   : in  std_logic;
        
        -- Payment Interface
        payment_done     : in  std_logic;
        payment_accepted : out std_logic;
        payment_request  : out std_logic;
        
        -- Barrier Controls
        barrier_Gin1     : out std_logic;  -- '1' = open
        barrier_Gin2     : out std_logic;
        barrier_Gout1    : out std_logic;
        barrier_Gout2    : out std_logic;
        
        -- Visual Indicators
        Green_Light      : out std_logic;
        Red_Light        : out std_logic;
        display          : out std_logic_vector(6 downto 0)
    );
end entity;

-- not so empty architecture
architecture Behavioral of Parking_Controller is

    -- declarations

    -- State machine types
    type gate_state_type is (IDLE, CAR_DETECTED, CAR_ENTERING, CAR_ENTERED);
    type exit_state_type is (IDLE, WAIT_PAYMENT, PAYMENT_OK, 
                              CAR_EXITING, CAR_EXITED);

    -- State signals for each gate
    signal state_Gin1, next_state_Gin1 : gate_state_type;
    signal state_Gin2, next_state_Gin2 : gate_state_type;
    signal state_Gout1, next_state_Gout1 : exit_state_type;
    signal state_Gout2, next_state_Gout2 : exit_state_type;

    -- Car counter
    signal car_count : integer range 0 to PARKING_CAPACITY := 0;
    
    -- Edge detection for sensors
    signal sensor_A_Gin1_prev,  sensor_B_Gin1_prev  : std_logic;
    signal sensor_A_Gin2_prev,  sensor_B_Gin2_prev  : std_logic;
    signal sensor_A_Gout1_prev, sensor_B_Gout1_prev : std_logic;
    signal sensor_A_Gout2_prev, sensor_B_Gout2_prev : std_logic;
    
    -- Increment/decrement flags
    signal inc_Gin1, inc_Gin2 : std_logic;
    signal dec_Gout1, dec_Gout2 : std_logic;
    
    -- Payment signals
    signal payment_accepted_Gout1, payment_accepted_Gout2 : std_logic;
    signal payment_request_Gout1,  payment_request_Gout2  : std_logic; -- (to avoid multiple drivers on the same signal: one per exit FSM, OR'd at output)

begin

    -- Task 2: state register process
    stateregister: process(clk, nrst)
    begin
        if nrst = '0' then
            -- Reset all states to IDLE
            state_Gin1  <= IDLE;
            state_Gin2  <= IDLE;
            state_Gout1 <= IDLE;
            state_Gout2 <= IDLE;

            -- Reset sensor history
            sensor_A_Gin1_prev  <= '0';
            sensor_B_Gin1_prev  <= '0';
            sensor_A_Gin2_prev  <= '0';
            sensor_B_Gin2_prev  <= '0';
            sensor_A_Gout1_prev <= '0';
            sensor_B_Gout1_prev <= '0';
            sensor_A_Gout2_prev <= '0';
            sensor_B_Gout2_prev <= '0';

        elsif rising_edge(clk) then
            -- Update states
            state_Gin1  <= next_state_Gin1;
            state_Gin2  <= next_state_Gin2;
            state_Gout1 <= next_state_Gout1;
            state_Gout2 <= next_state_Gout2;

            -- Store sensor values for edge detection
            sensor_A_Gin1_prev  <= sensor_A_Gin1;
            sensor_B_Gin1_prev  <= sensor_B_Gin1;
            sensor_A_Gin2_prev  <= sensor_A_Gin2;
            sensor_B_Gin2_prev  <= sensor_B_Gin2;
            sensor_A_Gout1_prev <= sensor_A_Gout1;
            sensor_B_Gout1_prev <= sensor_B_Gout1;
            sensor_A_Gout2_prev <= sensor_A_Gout2;
            sensor_B_Gout2_prev <= sensor_B_Gout2;
        end if;
    end process;

    -- Task 3: entry gate Gin1 state machine
    gin1: process(state_Gin1, sensor_A_Gin1, sensor_B_Gin1,
                  sensor_A_Gin1_prev, sensor_B_Gin1_prev, car_count)
    begin
        -- Default values
        next_state_Gin1 <= state_Gin1;
        barrier_Gin1 <= '0';
        inc_Gin1 <= '0';

        case state_Gin1 is
            when IDLE =>
                -- Check for car arrival and capacity
                if sensor_A_Gin1 = '1' and car_count < PARKING_CAPACITY then
                    next_state_Gin1 <= CAR_DETECTED;
                end if;

            when CAR_DETECTED =>
                -- Barrier opens here: sensor B is after the barrier,
                -- so the car cannot reach it while the barrier is closed
                barrier_Gin1 <= '1';
                if sensor_B_Gin1 = '1' then
                    next_state_Gin1 <= CAR_ENTERING;
                elsif sensor_A_Gin1 = '0' then
                    -- Car left without entering
                    next_state_Gin1 <= IDLE;
                end if;

            when CAR_ENTERING =>
                barrier_Gin1 <= '1'; -- Keep barrier open
                if sensor_A_Gin1 = '0' and sensor_B_Gin1 = '1' then
                    -- Car fully past the barrier
                    next_state_Gin1 <= CAR_ENTERED;
                elsif sensor_A_Gin1 = '1' and sensor_B_Gin1 = '0' then
                    -- Car is reversing
                    next_state_Gin1 <= CAR_DETECTED;
                end if;

            when CAR_ENTERED =>
                barrier_Gin1 <= '1';
                if sensor_B_Gin1 = '0' then
                    -- Car cleared sensor B: count it and close the barrier
                    inc_Gin1 <= '1';
                    next_state_Gin1 <= IDLE;
                end if;
        end case;
    end process;

    -- Task 3: entry gate Gin2 state machine (same as Gin1)
    gin2: process(state_Gin2, sensor_A_Gin2, sensor_B_Gin2,
                  sensor_A_Gin2_prev, sensor_B_Gin2_prev, car_count)
    begin
        -- Default values
        next_state_Gin2 <= state_Gin2;
        barrier_Gin2 <= '0';
        inc_Gin2 <= '0';

        case state_Gin2 is
            when IDLE =>
                -- Check for car arrival and capacity
                if sensor_A_Gin2 = '1' and car_count < PARKING_CAPACITY then
                    next_state_Gin2 <= CAR_DETECTED;
                end if;

            when CAR_DETECTED =>
                -- Barrier opens here: sensor B is after the barrier,
                -- so the car cannot reach it while the barrier is closed
                barrier_Gin2 <= '1';
                if sensor_B_Gin2 = '1' then
                    next_state_Gin2 <= CAR_ENTERING;
                elsif sensor_A_Gin2 = '0' then
                    -- Car left without entering
                    next_state_Gin2 <= IDLE;
                end if;

            when CAR_ENTERING =>
                barrier_Gin2 <= '1'; -- Keep barrier open
                if sensor_A_Gin2 = '0' and sensor_B_Gin2 = '1' then
                    -- Car fully past the barrier
                    next_state_Gin2 <= CAR_ENTERED;
                elsif sensor_A_Gin2 = '1' and sensor_B_Gin2 = '0' then
                    -- Car is reversing
                    next_state_Gin2 <= CAR_DETECTED;
                end if;

            when CAR_ENTERED =>
                barrier_Gin2 <= '1';
                if sensor_B_Gin2 = '0' then
                    -- Car cleared sensor B: count it and close the barrier
                    inc_Gin2 <= '1';
                    next_state_Gin2 <= IDLE;
                end if;
        end case;
    end process;

    -- Task 4: exit gate Gout1 state machine
    gout1: process(state_Gout1, sensor_A_Gout1, sensor_B_Gout1,
                   payment_done, car_count)
    begin
        -- Default values
        next_state_Gout1 <= state_Gout1;
        barrier_Gout1 <= '0';
        payment_request_Gout1 <= '0';
        payment_accepted_Gout1 <= '0';
        dec_Gout1 <= '0';

        case state_Gout1 is
            when IDLE =>
                -- Car at the exit, and there is at least one car inside
                if sensor_A_Gout1 = '1' and car_count > 0 then
                    next_state_Gout1 <= WAIT_PAYMENT;
                end if;

            when WAIT_PAYMENT =>
                payment_request_Gout1 <= '1'; -- Turn on payment light
                if payment_done = '1' then
                    next_state_Gout1 <= PAYMENT_OK;
                elsif sensor_A_Gout1 = '0' then
                    -- Car left without paying: go back to IDLE, otherwise
                    -- the next payment (payment_done is shared by both
                    -- exits) would open this barrier with no car here
                    next_state_Gout1 <= IDLE;
                end if;

            when PAYMENT_OK =>
                payment_accepted_Gout1 <= '1';
                -- Barrier opens here: sensor B is after the barrier
                barrier_Gout1 <= '1';
                if sensor_B_Gout1 = '1' then
                    next_state_Gout1 <= CAR_EXITING;
                end if;

            when CAR_EXITING =>
                barrier_Gout1 <= '1'; -- Keep barrier open
                if sensor_A_Gout1 = '0' and sensor_B_Gout1 = '1' then
                    -- Car fully past the barrier
                    next_state_Gout1 <= CAR_EXITED;
                elsif sensor_A_Gout1 = '1' and sensor_B_Gout1 = '0' then
                    -- Car is reversing (it already paid)
                    next_state_Gout1 <= PAYMENT_OK;
                end if;

            when CAR_EXITED =>
                barrier_Gout1 <= '1';
                if sensor_B_Gout1 = '0' then
                    -- Car cleared sensor B: count it and close the barrier
                    dec_Gout1 <= '1';
                    next_state_Gout1 <= IDLE;
                end if;
        end case;
    end process;

    -- Task 4: exit gate Gout2 state machine (same as Gout1)
    gout2: process(state_Gout2, sensor_A_Gout2, sensor_B_Gout2,
                   payment_done, car_count)
    begin
        -- Default values
        next_state_Gout2 <= state_Gout2;
        barrier_Gout2 <= '0';
        payment_request_Gout2 <= '0';
        payment_accepted_Gout2 <= '0';
        dec_Gout2 <= '0';

        case state_Gout2 is
            when IDLE =>
                -- Car at the exit, and there is at least one car inside
                if sensor_A_Gout2 = '1' and car_count > 0 then
                    next_state_Gout2 <= WAIT_PAYMENT;
                end if;

            when WAIT_PAYMENT =>
                payment_request_Gout2 <= '1'; -- Turn on payment light
                if payment_done = '1' then
                    next_state_Gout2 <= PAYMENT_OK;
                elsif sensor_A_Gout2 = '0' then
                    -- Car left without paying: go back to IDLE, otherwise
                    -- the next payment (payment_done is shared by both
                    -- exits) would open this barrier with no car here
                    next_state_Gout2 <= IDLE;
                end if;

            when PAYMENT_OK =>
                payment_accepted_Gout2 <= '1';
                -- Barrier opens here: sensor B is after the barrier
                barrier_Gout2 <= '1';
                if sensor_B_Gout2 = '1' then
                    next_state_Gout2 <= CAR_EXITING;
                end if;

            when CAR_EXITING =>
                barrier_Gout2 <= '1'; -- Keep barrier open
                if sensor_A_Gout2 = '0' and sensor_B_Gout2 = '1' then
                    -- Car fully past the barrier
                    next_state_Gout2 <= CAR_EXITED;
                elsif sensor_A_Gout2 = '1' and sensor_B_Gout2 = '0' then
                    -- Car is reversing (it already paid)
                    next_state_Gout2 <= PAYMENT_OK;
                end if;

            when CAR_EXITED =>
                barrier_Gout2 <= '1';
                if sensor_B_Gout2 = '0' then
                    -- Car cleared sensor B: count it and close the barrier
                    dec_Gout2 <= '1';
                    next_state_Gout2 <= IDLE;
                end if;
        end case;
    end process;

    -- Task 5: car counter
    -- All four flags are added in the same clock cycle, so two cars that
    -- finish entering/exiting at the same time are both counted
    -- (with the if/elsif version of the handout one of them would be lost)
    countermgt: process(clk, nrst)
        variable next_count : integer;
    begin
        if nrst = '0' then
            car_count <= 0;
        elsif rising_edge(clk) then
            next_count := car_count;

            -- Handle increments from entry gates
            if inc_Gin1 = '1' then
                next_count := next_count + 1;
            end if;
            if inc_Gin2 = '1' then
                next_count := next_count + 1;
            end if;

            -- Handle decrements from exit gates
            if dec_Gout1 = '1' then
                next_count := next_count - 1;
            end if;
            if dec_Gout2 = '1' then
                next_count := next_count - 1;
            end if;

            -- Keep the value inside 0 .. PARKING_CAPACITY
            if next_count > PARKING_CAPACITY then
                car_count <= PARKING_CAPACITY;
            elsif next_count < 0 then
                car_count <= 0;
            else
                car_count <= next_count;
            end if;
        end if;
    end process;

    -- Task 6: 7-segment display of the AVAILABLE spots
    -- (same segment codes as the int_to_7seg table of the handout,
    --  written as a process here instead of a function)
    display_decoder: process(car_count)
    begin
        case PARKING_CAPACITY - car_count is
            when 0      => display <= "0000001";  -- Display '0'
            when 1      => display <= "1001111";  -- Display '1'
            when 2      => display <= "0010010";  -- Display '2'
            when 3      => display <= "0000110";  -- Display '3'
            when 4      => display <= "1001100";  -- Display '4'
            when 5      => display <= "0100100";  -- Display '5'
            when 6      => display <= "0100000";  -- Display '6'
            when 7      => display <= "0001111";  -- Display '7'
            when others => display <= "1111111";  -- Error
        end case;
    end process;

    -- Control indicator lights
    Green_Light <= '1' when car_count < PARKING_CAPACITY else '0';
    Red_Light   <= '1' when car_count = PARKING_CAPACITY else '0';

    -- Payment request / accepted from either exit gate
    payment_request  <= payment_request_Gout1  or payment_request_Gout2;
    payment_accepted <= payment_accepted_Gout1 or payment_accepted_Gout2;

end architecture;