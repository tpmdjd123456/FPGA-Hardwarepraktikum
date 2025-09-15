------------------------------------------------------------------------------
--	Registerspeichers des ARM-SoC
------------------------------------------------------------------------------
--	Datum:		16.05.2022
--	Version:	0.2
------------------------------------------------------------------------------

library work;
use work.ArmTypes.all;
use work.ArmRegAddressTranslation.all;
use work.ArmConfiguration.all;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity ArmRegfile is
	Port ( REF_CLK 		: in std_logic;
	       REF_RST 		: in  std_logic;

	       REF_W_PORT_A_ENABLE	: in std_logic;
	       REF_W_PORT_B_ENABLE	: in std_logic;
	       REF_W_PORT_PC_ENABLE	: in std_logic;

	       REF_W_PORT_A_ADDR 	: in std_logic_vector(4 downto 0);
	       REF_W_PORT_B_ADDR 	: in std_logic_vector(4 downto 0);

	       REF_R_PORT_A_ADDR 	: in std_logic_vector(4 downto 0);
	       REF_R_PORT_B_ADDR 	: in std_logic_vector(4 downto 0);
	       REF_R_PORT_C_ADDR 	: in std_logic_vector(4 downto 0);

	       REF_W_PORT_A_DATA 	: in std_logic_vector(31 downto 0);
	       REF_W_PORT_B_DATA 	: in std_logic_vector(31 downto 0);
	       REF_W_PORT_PC_DATA 	: in std_logic_vector(31 downto 0);

	       REF_R_PORT_A_DATA 	: out std_logic_vector(31 downto 0);
	       REF_R_PORT_B_DATA 	: out std_logic_vector(31 downto 0);
	       REF_R_PORT_C_DATA 	: out std_logic_vector(31 downto 0)
       );
end entity ArmRegfile;

architecture behavioral of ArmRegfile is
	component RAM32M
		port (
			WCLK : in std_logic;
			ADDRA : in std_logic_vector(4 downto 0);
			ADDRB : in std_logic_vector(4 downto 0);
			ADDRC : in std_logic_vector(4 downto 0);
			ADDRD : in std_logic_vector(4 downto 0);
			DID : in std_logic_vector(1 downto 0);
			DOA : out std_logic_vector(1 downto 0);
			DOB : out std_logic_vector(1 downto 0);
			DOC : out std_logic_vector(1 downto 0);
			DOD : out std_logic_vector(1 downto 0);
			WED : in std_logic
		);
	end component RAM32M;

	type satz_array_typ is array (30 downto 0) of std_logic_vector(1 downto 0);
	signal satz_array : satz_array_typ;
	signal temp_dod : std_logic_vector(31 downto 0);

	signal SATZ_A_PORT_A_DATA : std_logic_vector(31 downto 0);
	signal SATZ_A_PORT_B_DATA : std_logic_vector(31 downto 0);
	signal SATZ_A_PORT_C_DATA : std_logic_vector(31 downto 0);

	signal SATZ_B_PORT_A_DATA : std_logic_vector(31 downto 0);
	signal SATZ_B_PORT_B_DATA : std_logic_vector(31 downto 0);
	signal SATZ_B_PORT_C_DATA : std_logic_vector(31 downto 0);

	signal SATZ_C_PORT_A_DATA : std_logic_vector(31 downto 0);
	signal SATZ_C_PORT_B_DATA : std_logic_vector(31 downto 0);
	signal SATZ_C_PORT_C_DATA : std_logic_vector(31 downto 0);

	signal W_PORT_A_ENABLE : std_logic;
	signal W_PORT_B_ENABLE : std_logic;
	signal W_PORT_PC_ENABLE : std_logic;

begin
--------------------------------------------------------------------------------
--	Auswahl und Einstellung der Registerspeicher-Implementierung
--	Version 2 des Registerspeichers nutzt Distributed RAM
--	Im HWPTI wird Version 2 implementiert, die ARM_SIM_LIB stellt
--	zu Debugging-Zwecken auch Version 1 zur Verfügung
--------------------------------------------------------------------------------
	REGFILE_VERSION : if USE_REGFILE_V2 generate
		-- Registerspeicher auf Basis von Distributed RAMW_PORT_A_ENABLE <= REF_W_PORT_A_ENABLE;
		W_PORT_B_ENABLE <= '1' when (REF_W_PORT_B_ENABLE = '1') and
			(REF_W_PORT_A_ENABLE = '0' or not (REF_W_PORT_A_ADDR = REF_W_PORT_B_ADDR)) else '0';
		W_PORT_PC_ENABLE <= '1' when (REF_W_PORT_PC_ENABLE = '1') and
			(REF_W_PORT_A_ENABLE = '0' or not (unsigned(REF_W_PORT_A_ADDR) = 15)) and
			(REF_W_PORT_B_ENABLE = '0' or not (unsigned(REF_W_PORT_B_ADDR) = 15)) else '0';

		process (REF_CLK)
		begin
			if rising_edge(REF_CLK) then
				if W_PORT_A_ENABLE = '1' then
					satz_array(to_integer(unsigned(REF_W_PORT_A_ADDR))) <= "01";
				end if;
				if W_PORT_B_ENABLE = '1' then
					satz_array(to_integer(unsigned(REF_W_PORT_B_ADDR))) <= "10";
				end if;
				if W_PORT_PC_ENABLE = '1' then
					satz_array(15) <= "11";
				end if;
			end if;
		end process;

		SATZ_A: for i in 0 to 15 generate
			RAM_A: RAM32M
			port map (
				WCLK => REF_CLK,
				ADDRA => REF_R_PORT_A_ADDR,
				ADDRB => REF_R_PORT_B_ADDR,
				ADDRC => REF_R_PORT_C_ADDR,
				ADDRD => REF_W_PORT_A_ADDR,
				DID => REF_W_PORT_A_DATA(2*i+1 downto 2*i),
				DOA => SATZ_A_PORT_A_DATA(2*i+1 downto 2*i),
				DOB => SATZ_A_PORT_B_DATA(2*i+1 downto 2*i),
				DOC => SATZ_A_PORT_C_DATA(2*i+1 downto 2*i),
				DOD => temp_dod(2*i+1 downto 2*i),
				WED => W_PORT_A_ENABLE
			);
		end generate;

		SATZ_B: for i in 0 to 15 generate
			RAM_B: RAM32M
			port map (
				WCLK => REF_CLK,
				ADDRA => REF_R_PORT_A_ADDR,
				ADDRB => REF_R_PORT_B_ADDR,
				ADDRC => REF_R_PORT_C_ADDR,
				ADDRD => REF_W_PORT_B_ADDR,
				DID => REF_W_PORT_B_DATA(2*i+1 downto 2*i),
				DOA => SATZ_B_PORT_A_DATA(2*i+1 downto 2*i),
				DOB => SATZ_B_PORT_B_DATA(2*i+1 downto 2*i),
				DOC => SATZ_B_PORT_C_DATA(2*i+1 downto 2*i),
				DOD => temp_dod(2*i+1 downto 2*i),
				WED => W_PORT_B_ENABLE
			);
		end generate;

		SATZ_C: for i in 0 to 15 generate
			RAM_C: RAM32M
			port map (
				WCLK => REF_CLK,
				ADDRA => REF_R_PORT_A_ADDR,
				ADDRB => REF_R_PORT_B_ADDR,
				ADDRC => REF_R_PORT_C_ADDR,
				ADDRD => std_logic_vector(to_unsigned(15,5)),
				DID => REF_W_PORT_PC_DATA(2*i+1 downto 2*i),
				DOA => SATZ_C_PORT_A_DATA(2*i+1 downto 2*i),
				DOB => SATZ_C_PORT_B_DATA(2*i+1 downto 2*i),
				DOC => SATZ_C_PORT_C_DATA(2*i+1 downto 2*i),
				DOD => temp_dod(2*i+1 downto 2*i),
				WED => W_PORT_PC_ENABLE
			);
		end generate;

		REF_R_PORT_A_DATA <= SATZ_A_PORT_A_DATA when satz_array(to_integer(unsigned(REF_R_PORT_A_ADDR))) = "01" else
							 SATZ_B_PORT_A_DATA when satz_array(to_integer(unsigned(REF_R_PORT_A_ADDR))) = "10" else
							 SATZ_C_PORT_A_DATA;

		REF_R_PORT_B_DATA <= SATZ_A_PORT_B_DATA when satz_array(to_integer(unsigned(REF_R_PORT_B_ADDR))) = "01" else
							 SATZ_B_PORT_B_DATA when satz_array(to_integer(unsigned(REF_R_PORT_B_ADDR))) = "10" else
							 SATZ_C_PORT_B_DATA;

		REF_R_PORT_C_DATA <= SATZ_A_PORT_C_DATA when satz_array(to_integer(unsigned(REF_R_PORT_C_ADDR))) = "01" else
							 SATZ_B_PORT_C_DATA when satz_array(to_integer(unsigned(REF_R_PORT_C_ADDR))) = "10" else
							 SATZ_C_PORT_C_DATA;


	end generate;
end architecture;

