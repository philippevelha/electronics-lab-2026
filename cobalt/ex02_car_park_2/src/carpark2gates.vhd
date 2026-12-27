library ieee;
use ieee.std_logic_1164.all;

entity Parking_Controller is
    generic(
        PARKING_CAPACITY : integer := 7
    );
    port(
        -- Clock and Reset
        clk              : in  std_logic;
        nrst             : in  std_logic;
        -- Entry Gate 1 Sensors
        sensor_A_Gin1    : in  std_logic; -- Before barrier
        sensor_B_Gin1    : in  std_logic; -- After barrier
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
        barrier_Gin1     : out std_logic; -- '1' = open
        barrier_Gin2     : out std_logic;
        barrier_Gout1    : out std_logic;
        barrier_Gout2    : out std_logic;
        -- Visual Indicators
        Green_Light      : out std_logic;
        Red_Light        : out std_logic;
        display          : out std_logic_vector(6 downto 0)
    );
end entity;

architecture Behavioral of Parking_Controller is
    -- State machine types
    type   gate_state_type               is (IDLE, CAR_DETECTED, CAR_ENTERING, CAR_ENTERED);
    type   exit_state_type               is (IDLE, WAIT_PAYMENT, PAYMENT_OK,
                                             CAR_EXITING, CAR_EXITED);
    -- State signals for each gate
    signal state_Gin1, next_state_Gin1   : gate_state_type;
    signal state_Gin2, next_state_Gin2   : gate_state_type;
    signal state_Gout1, next_state_Gout1 : exit_state_type;
    signal state_Gout2, next_state_Gout2 : exit_state_type;

    -- Car counter
    signal car_count : integer range 0 to PARKING_CAPACITY := 0;

    -- Increment/decrement flags
    signal inc_Gin1, inc_Gin2   : std_logic;
    signal dec_Gout1, dec_Gout2 : std_logic;

    -- Payment signals
    signal payment_accepted_Gout1, payment_accepted_Gout2 : std_logic;
    signal payment_request_Gout1, payment_request_Gout2   : std_logic;

    -- Converts a number to the 7-segment display (table from the lab handout)
    function int_to_7seg(value : integer) return std_logic_vector is
    begin
        case value is
            when 0      => return "0000001";
            when 1      => return "1001111";
            when 2      => return "0010010";
            when 3      => return "0000110";
            when 4      => return "1001100";
            when 5      => return "0100100";
            when 6      => return "0100000";
            when 7      => return "0001111";
            when others => return "1111111";
        end case;
    end function;
begin
    -- State registers
    stateregister : process(clk, nrst)
    begin
        if nrst = '0' then
            state_Gin1  <= IDLE;
            state_Gin2  <= IDLE;
            state_Gout1 <= IDLE;
            state_Gout2 <= IDLE;
        elsif rising_edge(clk) then
            state_Gin1  <= next_state_Gin1;
            state_Gin2  <= next_state_Gin2;
            state_Gout1 <= next_state_Gout1;
            state_Gout2 <= next_state_Gout2;
        end if;
    end process;

    -- Entry gate 1
    gin1 : process(state_Gin1, sensor_A_Gin1, sensor_B_Gin1, car_count, state_Gin2)
    begin
        next_state_Gin1 <= state_Gin1;
        barrier_Gin1    <= '0';
        inc_Gin1        <= '0';

        case state_Gin1 is
            when IDLE =>
                if sensor_A_Gin1 = '1' and car_count < PARKING_CAPACITY then
                    -- If there is only one spot left, wait for the other gate to finish
                    if car_count < PARKING_CAPACITY - 1 or state_Gin2 = IDLE then
                        next_state_Gin1 <= CAR_DETECTED;
                    end if;
                end if;

            when CAR_DETECTED =>
                barrier_Gin1 <= '1';
                if sensor_B_Gin1 = '1' then
                    next_state_Gin1 <= CAR_ENTERING;
                elsif sensor_A_Gin1 = '0' then
                    -- Car left without entering
                    next_state_Gin1 <= IDLE;
                end if;

            when CAR_ENTERING =>
                barrier_Gin1 <= '1';
                if sensor_A_Gin1 = '0' and sensor_B_Gin1 = '1' then
                    next_state_Gin1 <= CAR_ENTERED;
                elsif sensor_B_Gin1 = '0' then
                    -- Car is going back
                    next_state_Gin1 <= CAR_DETECTED;
                end if;

            when CAR_ENTERED =>
                barrier_Gin1 <= '1';
                -- Count the car only when it has passed completely
                if sensor_B_Gin1 = '0' then
                    inc_Gin1        <= '1';
                    next_state_Gin1 <= IDLE;
                end if;
        end case;
    end process;

    -- Entry gate 2
    gin2 : process(state_Gin2, sensor_A_Gin2, sensor_B_Gin2, car_count, state_Gin1, sensor_A_Gin1)
    begin
        next_state_Gin2 <= state_Gin2;
        barrier_Gin2    <= '0';
        inc_Gin2        <= '0';

        case state_Gin2 is
            when IDLE =>
                if sensor_A_Gin2 = '1' and car_count < PARKING_CAPACITY then
                    -- If there is only one spot left, Gin1 goes first
                    if car_count < PARKING_CAPACITY - 1 or (state_Gin1 = IDLE and sensor_A_Gin1 = '0') then
                        next_state_Gin2 <= CAR_DETECTED;
                    end if;
                end if;

            when CAR_DETECTED =>
                barrier_Gin2 <= '1';
                if sensor_B_Gin2 = '1' then
                    next_state_Gin2 <= CAR_ENTERING;
                elsif sensor_A_Gin2 = '0' then
                    -- Car left without entering
                    next_state_Gin2 <= IDLE;
                end if;

            when CAR_ENTERING =>
                barrier_Gin2 <= '1';
                if sensor_A_Gin2 = '0' and sensor_B_Gin2 = '1' then
                    next_state_Gin2 <= CAR_ENTERED;
                elsif sensor_B_Gin2 = '0' then
                    -- Car is going back
                    next_state_Gin2 <= CAR_DETECTED;
                end if;

            when CAR_ENTERED =>
                barrier_Gin2 <= '1';
                -- Count the car only when it has passed completely
                if sensor_B_Gin2 = '0' then
                    inc_Gin2        <= '1';
                    next_state_Gin2 <= IDLE;
                end if;
        end case;
    end process;

    -- Exit gate 1
    gout1 : process(state_Gout1, sensor_A_Gout1, sensor_B_Gout1, payment_done, car_count)
    begin
        next_state_Gout1       <= state_Gout1;
        barrier_Gout1          <= '0';
        dec_Gout1              <= '0';
        payment_request_Gout1  <= '0';
        payment_accepted_Gout1 <= '0';

        case state_Gout1 is
            when IDLE =>
                if sensor_A_Gout1 = '1' and car_count > 0 then
                    next_state_Gout1 <= WAIT_PAYMENT;
                end if;

            when WAIT_PAYMENT =>
                payment_request_Gout1 <= '1';
                -- The car must still be there when the payment arrives
                if payment_done = '1' and sensor_A_Gout1 = '1' then
                    next_state_Gout1 <= PAYMENT_OK;
                end if;

            when PAYMENT_OK =>
                payment_accepted_Gout1 <= '1';
                barrier_Gout1          <= '1';
                if sensor_B_Gout1 = '1' then
                    next_state_Gout1 <= CAR_EXITING;
                end if;

            when CAR_EXITING =>
                barrier_Gout1 <= '1';
                if sensor_A_Gout1 = '0' and sensor_B_Gout1 = '1' then
                    next_state_Gout1 <= CAR_EXITED;
                end if;

            when CAR_EXITED =>
                barrier_Gout1 <= '1';
                if sensor_B_Gout1 = '0' then
                    dec_Gout1        <= '1';
                    next_state_Gout1 <= IDLE;
                end if;
        end case;
    end process;

    -- Exit gate 2
    gout2 : process(state_Gout2, sensor_A_Gout2, sensor_B_Gout2, payment_done, car_count)
    begin
        next_state_Gout2       <= state_Gout2;
        barrier_Gout2          <= '0';
        dec_Gout2              <= '0';
        payment_request_Gout2  <= '0';
        payment_accepted_Gout2 <= '0';

        case state_Gout2 is
            when IDLE =>
                if sensor_A_Gout2 = '1' and car_count > 0 then
                    next_state_Gout2 <= WAIT_PAYMENT;
                end if;

            when WAIT_PAYMENT =>
                payment_request_Gout2 <= '1';
                -- The car must still be there when the payment arrives
                if payment_done = '1' and sensor_A_Gout2 = '1' then
                    next_state_Gout2 <= PAYMENT_OK;
                end if;

            when PAYMENT_OK =>
                payment_accepted_Gout2 <= '1';
                barrier_Gout2          <= '1';
                if sensor_B_Gout2 = '1' then
                    next_state_Gout2 <= CAR_EXITING;
                end if;

            when CAR_EXITING =>
                barrier_Gout2 <= '1';
                if sensor_A_Gout2 = '0' and sensor_B_Gout2 = '1' then
                    next_state_Gout2 <= CAR_EXITED;
                end if;

            when CAR_EXITED =>
                barrier_Gout2 <= '1';
                if sensor_B_Gout2 = '0' then
                    dec_Gout2        <= '1';
                    next_state_Gout2 <= IDLE;
                end if;
        end case;
    end process;

    -- Car counter
    -- Uses separate ifs (not elsif) so cars moving at the same time are all counted
    countermgt : process(clk, nrst)
        variable new_count : integer;
    begin
        if nrst = '0' then
            car_count <= 0;
        elsif rising_edge(clk) then
            new_count := car_count;
            if inc_Gin1 = '1' then
                new_count := new_count + 1;
            end if;
            if inc_Gin2 = '1' then
                new_count := new_count + 1;
            end if;
            if dec_Gout1 = '1' then
                new_count := new_count - 1;
            end if;
            if dec_Gout2 = '1' then
                new_count := new_count - 1;
            end if;

            -- Never go outside the range of car_count
            if new_count >= 0 and new_count <= PARKING_CAPACITY then
                car_count <= new_count;
            end if;
        end if;
    end process;

    -- Outputs
    payment_request  <= payment_request_Gout1 or payment_request_Gout2;
    payment_accepted <= payment_accepted_Gout1 or payment_accepted_Gout2;

    Green_Light <= '1' when car_count < PARKING_CAPACITY else '0';
    Red_Light   <= '1' when car_count = PARKING_CAPACITY else '0';

    -- Display shows the free spots
    display <= int_to_7seg(PARKING_CAPACITY - car_count);
end architecture;
