library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Parking_Controller is
    generic (PARKING_CAPACITY : integer := 7);
    port (
        clk, nrst : in std_logic;
        sensor_A_Gin1, sensor_B_Gin1 : in std_logic;
        sensor_A_Gin2, sensor_B_Gin2 : in std_logic;
        sensor_A_Gout1, sensor_B_Gout1 : in std_logic;
        sensor_A_Gout2, sensor_B_Gout2 : in std_logic;
        payment_done : in std_logic;
        payment_accepted, payment_request : out std_logic;
        barrier_Gin1, barrier_Gin2 : out std_logic;
        barrier_Gout1, barrier_Gout2 : out std_logic;
        Green_Light, Red_Light : out std_logic;
        display : out std_logic_vector(6 downto 0)
    );
end entity Parking_Controller;

architecture Behavioral of Parking_Controller is
    type gate_state_type is (IDLE, CAR_DETECTED, CAR_ENTERING, CAR_ENTERED);
    type exit_state_type is (IDLE, WAIT_PAYMENT, PAYMENT_OK, CAR_EXITING, CAR_EXITED);

    signal state_Gin1, next_state_Gin1 : gate_state_type;
    signal state_Gin2, next_state_Gin2 : gate_state_type;
    signal state_Gout1, next_state_Gout1 : exit_state_type;
    signal state_Gout2, next_state_Gout2 : exit_state_type;

    signal car_count : integer range 0 to PARKING_CAPACITY := 0;
    signal inc_Gin1, inc_Gin2, dec_Gout1, dec_Gout2 : std_logic;
    signal grant_Gin1, grant_Gin2, grant_Gout1, grant_Gout2 : std_logic;
    signal payment_accepted_Gout1, payment_accepted_Gout2 : std_logic;
    signal payment_request_Gout1, payment_request_Gout2 : std_logic;

    -- Active-low seven-segment decoder, as specified by the lab.
    function int_to_7seg(value : integer) return std_logic_vector is
    begin
        case value is
            when 0 => return "0000001";
            when 1 => return "1001111";
            when 2 => return "0010010";
            when 3 => return "0000110";
            when 4 => return "1001100";
            when 5 => return "0100100";
            when 6 => return "0100000";
            when 7 => return "0001111";
            when others => return "1111111";
        end case;
    end function;

begin
    assert PARKING_CAPACITY >= 1 and PARKING_CAPACITY <= 7
        report "This lab decoder supports capacities from 1 to 7"
        severity failure;

    -- Task 2: state register (asynchronous, active-low reset).
    stateregister: process(clk, nrst)
    begin
        if nrst = '0' then
            state_Gin1 <= IDLE;
            state_Gin2 <= IDLE;
            state_Gout1 <= IDLE;
            state_Gout2 <= IDLE;
        elsif rising_edge(clk) then
            state_Gin1 <= next_state_Gin1;
            state_Gin2 <= next_state_Gin2;
            state_Gout1 <= next_state_Gout1;
            state_Gout2 <= next_state_Gout2;
        end if;
    end process;

    -- Admission control: every non-IDLE entry reserves one space until
    -- completion or cancellation. Every non-IDLE exit reserves one car.
    -- Gate 1 wins if both gates compete for the last available resource.
    arbitration: process(state_Gin1, state_Gin2, state_Gout1, state_Gout2,
                         car_count, sensor_A_Gin1, sensor_A_Gin2,
                         sensor_A_Gout1, sensor_A_Gout2, payment_done, nrst)
        variable free_spots : integer;
        variable free_cars : integer;
    begin
        grant_Gin1 <= '0';
        grant_Gin2 <= '0';
        grant_Gout1 <= '0';
        grant_Gout2 <= '0';

        free_spots := PARKING_CAPACITY - car_count;
        if state_Gin1 /= IDLE then free_spots := free_spots - 1; end if;
        if state_Gin2 /= IDLE then free_spots := free_spots - 1; end if;

        free_cars := car_count;
        if state_Gout1 /= IDLE then free_cars := free_cars - 1; end if;
        if state_Gout2 /= IDLE then free_cars := free_cars - 1; end if;

        if nrst = '1' then
            if state_Gin1 = IDLE and sensor_A_Gin1 = '1' and free_spots > 0 then
                grant_Gin1 <= '1';
                free_spots := free_spots - 1;
            end if;
            if state_Gin2 = IDLE and sensor_A_Gin2 = '1' and free_spots > 0 then
                grant_Gin2 <= '1';
            end if;

            -- The single shared payment interface serves one waiting gate.
            -- Do not issue a new request until payment_done returns low.
            if state_Gout1 /= WAIT_PAYMENT and state_Gout2 /= WAIT_PAYMENT
                and payment_done = '0' and free_cars > 0 then
                if state_Gout1 = IDLE and sensor_A_Gout1 = '1' then
                    grant_Gout1 <= '1';
                elsif state_Gout2 = IDLE and sensor_A_Gout2 = '1' then
                    grant_Gout2 <= '1';
                end if;
            end if;
        end if;
    end process;

    -- Task 3: Entry gate 1.
    gin1: process(state_Gin1, sensor_A_Gin1, sensor_B_Gin1, grant_Gin1)
    begin
        next_state_Gin1 <= state_Gin1;
        barrier_Gin1 <= '0';
        inc_Gin1 <= '0';
        case state_Gin1 is
            when IDLE =>
                if grant_Gin1 = '1' then
                    next_state_Gin1 <= CAR_DETECTED;
                end if;
            when CAR_DETECTED =>
                barrier_Gin1 <= '1';
                if sensor_B_Gin1 = '1' then
                    next_state_Gin1 <= CAR_ENTERING;
                elsif sensor_A_Gin1 = '0' then
                    next_state_Gin1 <= IDLE;
                end if;
            when CAR_ENTERING =>
                barrier_Gin1 <= '1';
                if sensor_A_Gin1 = '0' and sensor_B_Gin1 = '1' then
                    next_state_Gin1 <= CAR_ENTERED;
                elsif sensor_A_Gin1 = '1' and sensor_B_Gin1 = '0' then
                    next_state_Gin1 <= CAR_DETECTED;
                end if;
            when CAR_ENTERED =>
                barrier_Gin1 <= '1';
                if sensor_B_Gin1 = '0' then
                    next_state_Gin1 <= IDLE;
                    inc_Gin1 <= '1';
                end if;
        end case;
    end process;

    -- Task 3: Entry gate 2.
    gin2: process(state_Gin2, sensor_A_Gin2, sensor_B_Gin2, grant_Gin2)
    begin
        next_state_Gin2 <= state_Gin2;
        barrier_Gin2 <= '0';
        inc_Gin2 <= '0';
        case state_Gin2 is
            when IDLE =>
                if grant_Gin2 = '1' then
                    next_state_Gin2 <= CAR_DETECTED;
                end if;
            when CAR_DETECTED =>
                barrier_Gin2 <= '1';
                if sensor_B_Gin2 = '1' then
                    next_state_Gin2 <= CAR_ENTERING;
                elsif sensor_A_Gin2 = '0' then
                    next_state_Gin2 <= IDLE;
                end if;
            when CAR_ENTERING =>
                barrier_Gin2 <= '1';
                if sensor_A_Gin2 = '0' and sensor_B_Gin2 = '1' then
                    next_state_Gin2 <= CAR_ENTERED;
                elsif sensor_A_Gin2 = '1' and sensor_B_Gin2 = '0' then
                    next_state_Gin2 <= CAR_DETECTED;
                end if;
            when CAR_ENTERED =>
                barrier_Gin2 <= '1';
                if sensor_B_Gin2 = '0' then
                    next_state_Gin2 <= IDLE;
                    inc_Gin2 <= '1';
                end if;
        end case;
    end process;

    -- Task 4: Exit gate 1.
    gout1: process(state_Gout1, sensor_A_Gout1, sensor_B_Gout1,
                   grant_Gout1, payment_done)
    begin
        next_state_Gout1 <= state_Gout1;
        barrier_Gout1 <= '0';
        payment_request_Gout1 <= '0';
        payment_accepted_Gout1 <= '0';
        dec_Gout1 <= '0';
        case state_Gout1 is
            when IDLE =>
                if grant_Gout1 = '1' then
                    next_state_Gout1 <= WAIT_PAYMENT;
                end if;
            when WAIT_PAYMENT =>
                payment_request_Gout1 <= '1';
                if sensor_A_Gout1 = '1' and payment_done = '1' then
                    next_state_Gout1 <= PAYMENT_OK;
                end if;
            when PAYMENT_OK =>
                payment_accepted_Gout1 <= '1';
                barrier_Gout1 <= '1';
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
                    next_state_Gout1 <= IDLE;
                    dec_Gout1 <= '1';
                end if;
        end case;
    end process;

    -- Task 4: Exit gate 2.
    gout2: process(state_Gout2, sensor_A_Gout2, sensor_B_Gout2,
                   grant_Gout2, payment_done)
    begin
        next_state_Gout2 <= state_Gout2;
        barrier_Gout2 <= '0';
        payment_request_Gout2 <= '0';
        payment_accepted_Gout2 <= '0';
        dec_Gout2 <= '0';
        case state_Gout2 is
            when IDLE =>
                if grant_Gout2 = '1' then
                    next_state_Gout2 <= WAIT_PAYMENT;
                end if;
            when WAIT_PAYMENT =>
                payment_request_Gout2 <= '1';
                if sensor_A_Gout2 = '1' and payment_done = '1' then
                    next_state_Gout2 <= PAYMENT_OK;
                end if;
            when PAYMENT_OK =>
                payment_accepted_Gout2 <= '1';
                barrier_Gout2 <= '1';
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
                    next_state_Gout2 <= IDLE;
                    dec_Gout2 <= '1';
                end if;
        end case;
    end process;

    -- Task 5: shared counter. Apply ALL events at each rising edge.
    countermgt: process(clk, nrst)
        variable next_count : integer;
    begin
        if nrst = '0' then
            car_count <= 0;
        elsif rising_edge(clk) then
            next_count := car_count;
            if inc_Gin1 = '1' then next_count := next_count + 1; end if;
            if inc_Gin2 = '1' then next_count := next_count + 1; end if;
            if dec_Gout1 = '1' then next_count := next_count - 1; end if;
            if dec_Gout2 = '1' then next_count := next_count - 1; end if;
            assert next_count >= 0 and next_count <= PARKING_CAPACITY
                report "Car counter out of range" severity failure;
            if next_count >= 0 and next_count <= PARKING_CAPACITY then
                car_count <= next_count;
            end if;
        end if;
    end process;

    -- Task 6: visual indicators and shared payment outputs.
    display <= int_to_7seg(PARKING_CAPACITY - car_count);
    Green_Light <= '1' when car_count < PARKING_CAPACITY else '0';
    Red_Light <= '1' when car_count = PARKING_CAPACITY else '0';
    payment_request <= payment_request_Gout1 or payment_request_Gout2;
    payment_accepted <= payment_accepted_Gout1 or payment_accepted_Gout2;
end architecture Behavioral;
