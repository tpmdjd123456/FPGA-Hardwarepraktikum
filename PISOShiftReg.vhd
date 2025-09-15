--------------------------------------------------------------------------------
-- PISO-Schieberegister als mögliche Grundlage für die Implementierung der RS232-
-- Schnittstelle im Hardwarepraktikum
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity PISOShiftReg is
	generic (
		WIDTH : integer := 8
	);
	port (
		CLK : in std_logic;
		CLK_EN : in std_logic;
		LOAD : in std_logic;
		D_IN : in std_logic_vector(WIDTH - 1 downto 0);
		D_OUT : out std_logic;
		LAST_BIT : out std_logic
	);
end entity PISOShiftReg;

architecture behavioral of PISOShiftReg is
	signal data : std_logic_vector(WIDTH - 1 downto 0) := (others => '0');
	signal counter : std_logic_vector(WIDTH - 2 downto 0) := (others => '1');
begin

	process (CLK) is
	begin
		if rising_edge(CLK) then
			if LOAD = '1' then
				data <= D_IN;
				counter <= (others => '0');
			elsif CLK_EN = '1' then
			
				data <= '0' & data(WIDTH - 1 downto 1);
				counter <= '1' & counter(WIDTH - 2 downto 1);
			end if;
		end if;
	end process;

	D_OUT <= data(0);
	LAST_BIT <= counter(0);

end architecture behavioral;