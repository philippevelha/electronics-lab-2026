library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Parking_Controller is
    generic (
        PARKING_CAPACITY : integer := 7
    );
    port (
        -- Clock and reset
        clk              : in  std_logic;
        nrst             : in  std_logic;

        -- Entry Gate 1 sensors
        sensor_A_Gin1    : in  std_logic;
        sensor_B_Gin1    : in  std_logic;

        -- Entry Gate 2 sensors
        sensor_A_Gin2    : in  std_logic;
        sensor_B_Gin2    : in  std_logic;

        -- Exit Gate 1 sensors
        sensor_A_Gout1   : in  std_logic;
        sensor_B_Gout1   : in  std_logic;

        -- Exit Gate 2 sensors
        sensor_A_Gout2   : in  std_logic;
        sensor_B_Gout2   : in  std_logic;

        -- Payment interface
        payment_done     : in  std_logic;
        payment_accepted : out std_logic;
        payment_request  : out std_logic;

        -- Barrier controls
        barrier_Gin1     : out std_logic;
        barrier_Gin2     : out std_logic;
        barrier_Gout1    : out std_logic;
        barrier_Gout2    : out std_logic;

        -- Visual indicators
        Green_Light      : out std_logic;
        Red_Light        : out std_logic;
        display          : out std_logic_vector(6 downto 0)
    );
end entity Parking_Controller;


architecture Behavioral of Parking_Controller is

    -- TASK 1: TYPES AND SIGNALS

    -- enter gate states
    type gate_state_type is (
        GIN_IDLE,
        CAR_DETECTED,
        CAR_ENTERING,
        CAR_ENTERED
    );

    -- exit gate states
    type exit_state_type is (
        GOUT_IDLE,
        WAIT_PAYMENT,
        PAYMENT_OK,
        CAR_EXITING,
        CAR_EXITED
    );

    -- state registers and next states
    signal state_Gin1, next_state_Gin1 : gate_state_type := GIN_IDLE;
    signal state_Gin2, next_state_Gin2 : gate_state_type := GIN_IDLE;

    signal state_Gout1, next_state_Gout1 : exit_state_type := GOUT_IDLE;
    signal state_Gout2, next_state_Gout2 : exit_state_type := GOUT_IDLE;

    -- n of occupied spaces
    signal car_count : integer range 0 to PARKING_CAPACITY := 0;

    -- counter control pulses
    signal inc_Gin1, inc_Gin2 : std_logic := '0';
    signal dec_Gout1, dec_Gout2 : std_logic := '0';

    -- payment signals for exit gates
    signal payment_accepted_Gout1 : std_logic := '0';
    signal payment_accepted_Gout2 : std_logic := '0';

    signal payment_request_Gout1 : std_logic := '0';
    signal payment_request_Gout2 : std_logic := '0';

    -- gate reservation signals
    signal committed_in1, committed_in2 : integer range 0 to 1;
    signal committed_out1, committed_out2 : integer range 0 to 1;

    signal arriving_in1 : integer range 0 to 1;
    signal arriving_out1 : integer range 0 to 1;

    -- payment signals
    signal pay_ok_Gout1 : std_logic;
    signal pay_ok_Gout2 : std_logic;


    -- TASK 6: SEVEN-SEGMENT DISPLAY FUNCTION, segments abcdefg


    function int_to_7seg(value : integer)
        return std_logic_vector is

        variable result : std_logic_vector(6 downto 0);

    begin

        case value is

            when 0 => result := "0000001";

            when 1 => result := "1001111";

            when 2 => result := "0010010";

            when 3 => result := "0000110";

            when 4 => result := "1001100";

            when 5 => result := "0100100";

            when 6 => result := "0100000";

            when 7 => result := "0001111";

            when others => result := "1111111";

        end case;

        return result;

    end function;

    -- INTEGER CONVERSION FUNCTION

    function b2i(b : std_logic) return integer is

    begin

        if b = '1' then
            return 1;
        else
            return 0;
        end if;

    end function;


begin

    -- CAPACITY VALIDATION

    assert PARKING_CAPACITY >= 1 and PARKING_CAPACITY <= 7
        report "PARKING_CAPACITY must be between 1 and 7"
        severity failure;


    -- TASK 2: STATE REGISTERS

    stateregister : process(clk, nrst)

    begin

        if nrst = '0' then

            state_Gin1 <= GIN_IDLE;
            state_Gin2 <= GIN_IDLE;

            state_Gout1 <= GOUT_IDLE;
            state_Gout2 <= GOUT_IDLE;

        elsif rising_edge(clk) then

            state_Gin1 <= next_state_Gin1;
            state_Gin2 <= next_state_Gin2;

            state_Gout1 <= next_state_Gout1;
            state_Gout2 <= next_state_Gout2;

        end if;

    end process;


    -- RESERVATION LOGIC

    -- entry reservations
    committed_in1 <= 1 when
        (state_Gin1 = CAR_DETECTED or
         state_Gin1 = CAR_ENTERING)
        else 0;

    committed_in2 <= 1 when
        (state_Gin2 = CAR_DETECTED or
         state_Gin2 = CAR_ENTERING)
        else 0;

    -- Gin1 gets priority if both gates detect a car together
    arriving_in1 <= 1 when
        (state_Gin1 = GIN_IDLE and sensor_A_Gin1 = '1')
        else 0;


    -- exit reservations
    committed_out1 <= 1 when
        (state_Gout1 = WAIT_PAYMENT or
         state_Gout1 = PAYMENT_OK or
         state_Gout1 = CAR_EXITING)
        else 0;

    committed_out2 <= 1 when
        (state_Gout2 = WAIT_PAYMENT or
         state_Gout2 = PAYMENT_OK or
         state_Gout2 = CAR_EXITING)
        else 0;

    -- Gout1 gets priority if both gates request an exit together
    arriving_out1 <= 1 when
        (state_Gout1 = GOUT_IDLE and sensor_A_Gout1 = '1')
        else 0;


    -- PAYMENT ARBITRATION

    pay_ok_Gout1 <= '0' when
        state_Gout2 = PAYMENT_OK
        else '1';

    pay_ok_Gout2 <= '0' when
        (state_Gout1 = WAIT_PAYMENT or
         state_Gout1 = PAYMENT_OK)
        else '1';


    -- TASK 3: ENTRY GATE 1

    gin1 : process(state_Gin1, sensor_A_Gin1,
                   sensor_B_Gin1, car_count, committed_in2)

    begin

        next_state_Gin1 <= state_Gin1;

        barrier_Gin1 <= '0';
        inc_Gin1 <= '0';

        case state_Gin1 is

            when GIN_IDLE =>

                if sensor_A_Gin1 = '1' and
                   car_count + committed_in2 < PARKING_CAPACITY then

                    next_state_Gin1 <= CAR_DETECTED;

                end if;


            when CAR_DETECTED =>

                barrier_Gin1 <= '1';

                if sensor_B_Gin1 = '1' then

                    next_state_Gin1 <= CAR_ENTERING;

                elsif sensor_A_Gin1 = '0' then

                    next_state_Gin1 <= GIN_IDLE;

                end if;


            when CAR_ENTERING =>

                barrier_Gin1 <= '1';

                if sensor_A_Gin1 = '0' and
                   sensor_B_Gin1 = '1' then

                    next_state_Gin1 <= CAR_ENTERED;
                    inc_Gin1 <= '1';

                elsif sensor_A_Gin1 = '1' and
                      sensor_B_Gin1 = '0' then

                    next_state_Gin1 <= CAR_DETECTED;

                end if;


            when CAR_ENTERED =>

                barrier_Gin1 <= '1';

                if sensor_B_Gin1 = '0' then

                    next_state_Gin1 <= GIN_IDLE;

                end if;

        end case;

    end process;


    -- TASK 3: ENTRY GATE 2

    gin2 : process(state_Gin2, sensor_A_Gin2,
                   sensor_B_Gin2, car_count,
                   committed_in1, arriving_in1)

    begin

        next_state_Gin2 <= state_Gin2;

        barrier_Gin2 <= '0';
        inc_Gin2 <= '0';

        case state_Gin2 is

            when GIN_IDLE =>

                if sensor_A_Gin2 = '1' and
                   car_count + committed_in1 + arriving_in1
                   < PARKING_CAPACITY then

                    next_state_Gin2 <= CAR_DETECTED;

                end if;


            when CAR_DETECTED =>

                barrier_Gin2 <= '1';

                if sensor_B_Gin2 = '1' then

                    next_state_Gin2 <= CAR_ENTERING;

                elsif sensor_A_Gin2 = '0' then

                    next_state_Gin2 <= GIN_IDLE;

                end if;


            when CAR_ENTERING =>

                barrier_Gin2 <= '1';

                if sensor_A_Gin2 = '0' and
                   sensor_B_Gin2 = '1' then

                    next_state_Gin2 <= CAR_ENTERED;
                    inc_Gin2 <= '1';

                elsif sensor_A_Gin2 = '1' and
                      sensor_B_Gin2 = '0' then

                    next_state_Gin2 <= CAR_DETECTED;

                end if;


            when CAR_ENTERED =>

                barrier_Gin2 <= '1';

                if sensor_B_Gin2 = '0' then

                    next_state_Gin2 <= GIN_IDLE;

                end if;

        end case;

    end process;


    -- TASK 4: EXIT GATE 1

    gout1 : process(state_Gout1, sensor_A_Gout1,
                    sensor_B_Gout1, payment_done,
                    car_count, committed_out2, pay_ok_Gout1)

    begin

        next_state_Gout1 <= state_Gout1;

        barrier_Gout1 <= '0';

        payment_request_Gout1 <= '0';
        payment_accepted_Gout1 <= '0';

        dec_Gout1 <= '0';

        case state_Gout1 is

            when GOUT_IDLE =>

                if sensor_A_Gout1 = '1' and
                   car_count > committed_out2 then

                    next_state_Gout1 <= WAIT_PAYMENT;

                end if;


            when WAIT_PAYMENT =>

                payment_request_Gout1 <= '1';

                if sensor_A_Gout1 = '0' then

                    next_state_Gout1 <= GOUT_IDLE;

                elsif payment_done = '1' and
                      pay_ok_Gout1 = '1' then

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

                if sensor_A_Gout1 = '0' and
                   sensor_B_Gout1 = '1' then

                    next_state_Gout1 <= CAR_EXITED;
                    dec_Gout1 <= '1';

                end if;


            when CAR_EXITED =>

                barrier_Gout1 <= '1';

                if sensor_B_Gout1 = '0' then

                    next_state_Gout1 <= GOUT_IDLE;

                end if;

        end case;

    end process;


    -- TASK 4: EXIT GATE 2

    gout2 : process(state_Gout2, sensor_A_Gout2,
                    sensor_B_Gout2, payment_done,
                    car_count, committed_out1,
                    arriving_out1, pay_ok_Gout2)

    begin

        next_state_Gout2 <= state_Gout2;

        barrier_Gout2 <= '0';

        payment_request_Gout2 <= '0';
        payment_accepted_Gout2 <= '0';

        dec_Gout2 <= '0';

        case state_Gout2 is

            when GOUT_IDLE =>

                if sensor_A_Gout2 = '1' and
                   car_count > committed_out1 + arriving_out1 then

                    next_state_Gout2 <= WAIT_PAYMENT;

                end if;


            when WAIT_PAYMENT =>

                payment_request_Gout2 <= '1';

                if sensor_A_Gout2 = '0' then

                    next_state_Gout2 <= GOUT_IDLE;

                elsif payment_done = '1' and
                      pay_ok_Gout2 = '1' then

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

                if sensor_A_Gout2 = '0' and
                   sensor_B_Gout2 = '1' then

                    next_state_Gout2 <= CAR_EXITED;
                    dec_Gout2 <= '1';

                end if;


            when CAR_EXITED =>

                barrier_Gout2 <= '1';

                if sensor_B_Gout2 = '0' then

                    next_state_Gout2 <= GOUT_IDLE;

                end if;

        end case;

    end process;


    -- TASK 5: CAR COUNTER MANAGEMENT

    countermgt : process(clk, nrst)

        variable v : integer;

    begin

        if nrst = '0' then

            car_count <= 0;

        elsif rising_edge(clk) then

            v := car_count
                 + b2i(inc_Gin1)
                 + b2i(inc_Gin2)
                 - b2i(dec_Gout1)
                 - b2i(dec_Gout2);

            -- safety limit
            if v > PARKING_CAPACITY then

                v := PARKING_CAPACITY;

            elsif v < 0 then

                v := 0;

            end if;

            car_count <= v;

        end if;

    end process;


    -- TASK 6: DISPLAY AND INDICATOR LIGHTS

    -- display available spaces
    display <= int_to_7seg(PARKING_CAPACITY - car_count);

    -- green light when spaces are available
    Green_Light <= '1' when
        car_count < PARKING_CAPACITY
        else '0';

    -- red light when parking is full
    Red_Light <= '1' when
        car_count = PARKING_CAPACITY
        else '0';


    -- SHARED PAYMENT OUTPUTS

    payment_accepted <= payment_accepted_Gout1 or
                        payment_accepted_Gout2;

    payment_request <= payment_request_Gout1 or
                       payment_request_Gout2;


end architecture Behavioral;
