
library ieee;
use ieee.std_logic_1164.all;

entity ArmPriorityVectorFilter is
	port(
		PVF_VECTOR_UNFILTERED	: in std_logic_vector(15 downto 0);
		PVF_VECTOR_FILTERED	: out std_logic_vector(15 downto 0)
	    );
end entity ArmPriorityVectorFilter;

architecture structure of ArmPriorityVectorFilter is

begin

process (PVF_VECTOR_UNFILTERED) begin
        PVF_VECTOR_FILTERED <= (others => '0');

        for i in 0 to PVF_VECTOR_UNFILTERED'length - 1 loop
            if PVF_VECTOR_UNFILTERED(i) = '1' then
                PVF_VECTOR_FILTERED(i) <= '1';
                exit;
            end if;
        end loop;
    end process;


end architecture structure;

