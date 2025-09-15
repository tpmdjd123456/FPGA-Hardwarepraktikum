--------------------------------------------------------------------------------
--	Testbench-Vorlage des HWPR-Bitaddierers.
--------------------------------------------------------------------------------
--	Datum:		??.??.2013
--	Version:	?.??
--------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;

--------------------------------------------------------------------------------
--	In TB_TOOLS kann, wenn gewuenscht die Funktion SLV_TO_STRING() zur
--	Ermittlung der Stringrepraesentation eines std_logic_vektor verwendet
--	werden und SEPARATOR_LINE fuer eine horizontale Trennlinie in Ausgaben.
--------------------------------------------------------------------------------
library work;
use work.TB_TOOLS.all;

entity ArmRegisterBitAdder_TB is
end ArmRegisterBitAdder_TB;

architecture testbench of ArmRegisterBitAdder_tb is 

	component ArmRegisterBitAdder
	port(
		RBA_REGLIST	: in std_logic_vector(15 downto 0);          
		RBA_NR_OF_REGS	: out std_logic_vector(4 downto 0)
		);
	end component ArmRegisterBitAdder;
signal RBA_NR_OF_REGS : std_logic_vector(4 downto 0);
signal RBA_REGLIST : std_logic_vector(15 downto 0) := (others => '0') ;


begin
--	Unit Under Test
	UUT: ArmRegisterBitAdder port map(
		RBA_REGLIST	=> RBA_REGLIST,
		RBA_NR_OF_REGS	=> RBA_NR_OF_REGS
	);


--	Testprozess
	tb : process is
  variable Fehler  : Integer := 0 ; 
	begin
	wait for 100 ns;
    -----------------------------------------------        

   -- Test case 0: NR_OF_REGS = 0
        RBA_REGLIST <= (others => '0');
        wait for 12 ns;
        assert (RBA_NR_OF_REGS = "00000") report "Failure when RBA_NR_OF_REGS = 0" severity error;
        wait for 10 ns;
        
        assert (RBA_NR_OF_REGS'stable(10 ns)) report "unstable  when RBA_NR_OF_REGS = 0" severity error;
        if ( not RBA_NR_OF_REGS'stable(10 ns) or RBA_NR_OF_REGS /= "00000" ) then  Fehler := Fehler + 1;
        end if;

        -- Test case 1: NR_OF_REGS = 1
        RBA_REGLIST <= "0000000001000000";
        wait for 12 ns;
        assert (RBA_NR_OF_REGS = "00001") report "Failure when RBA_NR_OF_REGS = 1" severity error;
        wait for 10 ns;
        assert (RBA_NR_OF_REGS'stable(10 ns)) report "unstable  when RBA_NR_OF_REGS = 1" severity error;
        if (  not RBA_NR_OF_REGS'stable(10 ns) or RBA_NR_OF_REGS /= "00001") then
            Fehler := Fehler + 1;
        end if;

        -- Test case 2: NR_OF_REGS = 1
        RBA_REGLIST <= "1000000000000000";
        wait for 12 ns;
        assert (RBA_NR_OF_REGS = "00001") report "Failure when RBA_NR_OF_REGS = 1" severity error;
        wait for 10 ns;
        assert (RBA_NR_OF_REGS'stable(10 ns)) report "unstable  when RBA_NR_OF_REGS =1" severity error;
        if (RBA_NR_OF_REGS /= "00001" or not RBA_NR_OF_REGS'stable(10 ns)) then
            Fehler := Fehler + 1;
        end if;

        -- Test case 3: NR_OF_REGS = 2
        RBA_REGLIST <= "1000000000001000";
        wait for 12 ns;
        assert (RBA_NR_OF_REGS = "00010") report "Failure when RBA_NR_OF_REGS = 2" severity error;
        wait for 10 ns;
        assert (RBA_NR_OF_REGS'stable(10 ns)) report "unstable  when RBA_NR_OF_REGS = 2" severity error;
        if (RBA_NR_OF_REGS /= "00010" or not RBA_NR_OF_REGS'stable(10 ns)) then
            Fehler := Fehler + 1;
        end if;

        -- Test case 4: NR_OF_REGS = 3
        RBA_REGLIST <= "1000000000101000";
        wait for 11 ns;
        assert (RBA_NR_OF_REGS = "00011") report "Failure when RBA_NR_OF_REGS = 3" severity error;
        wait for 10 ns;
        assert (RBA_NR_OF_REGS'stable(10 ns)) report "unstable  when RBA_NR_OF_REGS = 3" severity error;
        if (RBA_NR_OF_REGS /= "00011" or not RBA_NR_OF_REGS'stable(10 ns)) then
            Fehler := Fehler + 1;
        end if;

        -- Test case 5: NR_OF_REGS = 4
        RBA_REGLIST <= "1000000110001000";
        wait for 12 ns;
        assert (RBA_NR_OF_REGS = "00100") report "Failure when RBA_NR_OF_REGS = 4" severity error;
        wait for 10 ns;
        assert (RBA_NR_OF_REGS'stable(10 ns)) report "unstable  when RBA_NR_OF_REGS = 4" severity error;
        if (RBA_NR_OF_REGS /= "00100" or not RBA_NR_OF_REGS'stable(10 ns)) then
            Fehler := Fehler + 1;
        end if;

        -- Test case 6: NR_OF_REGS = 5
        RBA_REGLIST <= (others => '0');
        RBA_REGLIST(15) <= '1';
        RBA_REGLIST(3) <= '1';
        RBA_REGLIST(2) <= '1';
        RBA_REGLIST(1) <= '1';
        RBA_REGLIST(0) <= '1';
        wait for 11 ns;
        assert (RBA_NR_OF_REGS = "00101") report "Failure when RBA_NR_OF_REGS = 5" severity error;
        wait for 10 ns;
        assert (RBA_NR_OF_REGS'stable(10 ns)) report "unstable  when RBA_NR_OF_REGS = 5" severity error;
        if (RBA_NR_OF_REGS /= "00101" or not RBA_NR_OF_REGS'stable(10 ns)) then
            Fehler := Fehler + 1;
        end if;

RBA_REGLIST <= (others => '0') ;
           
           
            RBA_REGLIST(0) <= '1' ;
            RBA_REGLIST(1) <= '1' ;
            RBA_REGLIST(2) <= '1' ;
             RBA_REGLIST(3) <= '1' ;
            RBA_REGLIST(10) <= '1' ;
             RBA_REGLIST(15) <= '1' ;
            wait for 12 ns;
            assert (RBA_NR_OF_REGS = "00110") report "Failure when RBA_NR_OF_REGS= 6" severity error;
            if ((not(RBA_NR_OF_REGS = "00110")) or (not(RBA_NR_OF_REGS'stable(10 ns)))) then
                Fehler := Fehler + 1;
            end if;


        -- Test case 8: NR_OF_REGS = 7
        RBA_REGLIST <= (others => '0');
        
        
        RBA_REGLIST(0) <= '1';
        RBA_REGLIST(1) <= '1';
        RBA_REGLIST(2) <= '1';
        RBA_REGLIST(3) <= '1';
       
        RBA_REGLIST(7) <= '1';
        RBA_REGLIST(8) <= '1';
        RBA_REGLIST(15) <= '1';
        wait for 12 ns;
        assert (RBA_NR_OF_REGS = "00111") report "Failure when RBA_NR_OF_REGS = 7" severity error;
        wait for 10 ns;
        assert (RBA_NR_OF_REGS'stable(10 ns)) report "unstable  when RBA_NR_OF_REGS = 7" severity error;
        if (RBA_NR_OF_REGS /= "00111" or not RBA_NR_OF_REGS'stable(10 ns)) then
            Fehler := Fehler + 1;
        end if;

        -- Test case 9: NR_OF_REGS = 8
        RBA_REGLIST <= "1010101010101001";
        wait for 12 ns;
        assert (RBA_NR_OF_REGS = "01000") report "Failure when RBA_NR_OF_REGS= 8" severity error;
        wait for 10 ns;
        assert (RBA_NR_OF_REGS'stable(10 ns)) report "unstable  when RBA_NR_OF_REGS = 8" severity error;
        if ( not RBA_NR_OF_REGS'stable(10 ns) or RBA_NR_OF_REGS /= "01000") then
            Fehler := Fehler + 1;
        end if;

        -- Test case 10: NR_OF_REGS = 16
        RBA_REGLIST <= (others => '1');
        wait for 12 ns;
        assert (RBA_NR_OF_REGS = "10000") report "Failure when RBA_NR_OF_REGS = 16" severity error;
        wait for 10 ns;
        assert (RBA_NR_OF_REGS'stable(10 ns)) report "unstable  when RBA_NR_OF_REGS = 16" severity error;
        if (RBA_NR_OF_REGS /= "10000" or not RBA_NR_OF_REGS'stable(10 ns)) then Fehler := Fehler + 1;
        end if;

        -- Test case 11: NR_OF_REGS = 15
        RBA_REGLIST <= "1111111110111111";
        wait for 11 ns;
        assert (RBA_NR_OF_REGS = "01111") report "Failure when RBA_NR_OF_REGS = 15" severity error;
        wait for 10 ns;
        assert (RBA_NR_OF_REGS'stable(10 ns)) report "unstable  when RBA_NR_OF_REGS = 15" severity error;
        if (RBA_NR_OF_REGS /= "01111" or not RBA_NR_OF_REGS'stable(10 ns)) then
            Fehler := Fehler + 1;
        end if;

        -- Test case 12: NR_OF_REGS = 14
        RBA_REGLIST <= "1111111010111111";
        wait for 12 ns;
        assert (RBA_NR_OF_REGS = "01110") report "Failure when RBA_NR_OF_REGS= 14" severity error;
        wait for 10 ns;
        assert (RBA_NR_OF_REGS'stable(10 ns)) report "unstable  when RBA_NR_OF_REGS = 14" severity error;
        if (RBA_NR_OF_REGS /= "01110" or not RBA_NR_OF_REGS'stable(10 ns)) then
            Fehler := Fehler + 1;
        end if;

        -- Test case 13: NR_OF_REGS = 13
        RBA_REGLIST <= "1111111010111110";
        wait for 12 ns;
        assert (RBA_NR_OF_REGS = "01101") report "Failure when RBA_NR_OF_REGS = 13" severity error;
        wait for 10 ns;
        assert (RBA_NR_OF_REGS'stable(10 ns)) report "unstable  when RBA_NR_OF_REGS = 13" severity error;
        if (  not RBA_NR_OF_REGS'stable(10 ns) or RBA_NR_OF_REGS /= "01101") then
            Fehler := Fehler + 1;
        end if;

        -- Test case 14: NR_OF_REGS = 12
        RBA_REGLIST <= "1111111010111100";
        wait for 12 ns;
        assert (RBA_NR_OF_REGS = "01100") report "Failure when RBA_NR_OF_REGSS = 12" severity error;
        wait for 10 ns;
        assert (RBA_NR_OF_REGS'stable(10 ns)) report "unstable  when RBA_NR_OF_REGS = 12" severity error;
        if (RBA_NR_OF_REGS /= "01100" or not RBA_NR_OF_REGS'stable(10 ns)) then
            Fehler := Fehler + 1;
        end if;

        -- Test case 15: NR_OF_REGS = 11
        RBA_REGLIST <= "1111110010111100";
        wait for 12 ns;
        assert (RBA_NR_OF_REGS = "01011") report "Failure when RBA_NR_OF_REGS = 11" severity error;
        wait for 10 ns;
        assert (RBA_NR_OF_REGS'stable(10 ns)) report "unstable  when RBA_NR_OF_REGS = 11" severity error;
        if  ( not RBA_NR_OF_REGS'stable(10 ns) or RBA_NR_OF_REGS /= "01011") then
            Fehler := Fehler + 1;
        end if;

        -- Test case 16: NR_OF_REGS = 9
        RBA_REGLIST <= "1010101010101101";
        wait for 12 ns;
        assert (RBA_NR_OF_REGS = "01001") report "Failure when RBA_NR_OF_REGS = 9" severity error;
        wait for 10 ns;
        assert (RBA_NR_OF_REGS'stable(10 ns)) report "unstable  when RBA_NR_OF_REGS = 9" severity error;
        if (RBA_NR_OF_REGS /= "01001" or not RBA_NR_OF_REGS'stable(10 ns)) then
            Fehler := Fehler + 1;
        end if;

        -- Test case 17: NR_OF_REGS = 10
        RBA_REGLIST <= "1110101010101101";
        wait for 12 ns;
        assert (RBA_NR_OF_REGS = "01010") report "Failure when RBA_NR_OF_REGS = 10" severity error;
        wait for 10 ns;
        assert (RBA_NR_OF_REGS'stable(10 ns)) report "unstable  when RBA_NR_OF_REGS = 10" severity error;
        if (RBA_NR_OF_REGS /= "01010" or not RBA_NR_OF_REGS'stable(10 ns)) then
            Fehler := Fehler + 1;
        end if;

        -- Checkinggggg 
        if (Fehler /= 0) then
            report " --> funktionstest  nicht bestanden : " & integer'image(Fehler) & " Fehlers";
        else
            report " --> funktionstest bestanden  :)) ";
        end if;

		report SEPARATOR_LINE;	
		report " EOT (END OF TEST) - Diese Fehlermeldung stoppt den Simulator unabhaengig von tatsaechlich aufgetretenen Fehlern!" severity failure; 
--	Unbegrenztes Anhalten des Testbench Prozess
		wait;
	end process tb;
end architecture testbench;
