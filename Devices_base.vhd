

package delaypack is
	constant delay_rom : time := 8 ns;
	constant delay_ram : time := 4 ns;
	constant delay_IO : time := 6 ns;
end delaypack; 


------------------------------------------------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use work.delaypack.all;
USE ieee.numeric_std.ALL;
use work.mypack.all;
use work.cpu_archi_pack.all;

entity rom is
	generic (programme : natural := 1);
	port (cs, oe  : in std_logic; 
		addr : in std_logic_vector (6 downto 0);
		data: out std_logic_vector(7 downto 0));
end rom;

architecture arch_rom of rom is
	
	FUNCTION choix_programme (num : natural) RETURN array_octet IS
	BEGIN
		CASE num IS
			WHEN 1      => RETURN Program_test1;
			WHEN 2      => RETURN Program_test2;
			WHEN OTHERS => RETURN Program_test3;
		END CASE;
	END choix_programme;

	signal memoire : array_octet (127 downto 0):= choix_programme(programme);

begin

	process (cs, oe)
		VARIABLE vect_in : Unsigned(6 downto 0);

	begin
		data <= ('Z','Z','Z','Z','Z','Z','Z','Z');
		if cs = '1'  and oe = '1' then 
			vect_in := Unsigned(addr); 
			data <= memoire(To_integer(vect_in)) after delay_rom;
		end if;
		
	end process;
end arch_rom;
				


library ieee;
use ieee.std_logic_1164.all;
use work.delaypack.all;
USE ieee.numeric_std.ALL;
use work.mypack.all;
use work.cpu_archi_pack.all;

entity ram is
	port (cs, rd, wr : in std_logic; 
		addr : in std_logic_vector (5 downto 0);
		data: inout std_logic_vector(7 downto 0));
end ram;

architecture arch_ram of ram is

	signal memoire : array_octet (63 downto 0):= (0 => X"11", 1 => X"12", 2 => X"13",3 => X"14", 4 => X"15",
									 5 => X"16", 6 => X"17", 7 => X"18", 8 => X"19", 9 => X"1A", others =>X"FF");

begin

	process (cs, wr, rd)
		VARIABLE vect_in : Unsigned(5 downto 0);

	begin
		data <= ('Z','Z','Z','Z','Z','Z','Z','Z');
		if cs = '1' then 
			vect_in := Unsigned(addr); 
			if wr = '1' then
				memoire(To_integer(vect_in)) <= data after delay_ram;
			elsif rd = '1' then
				data <= memoire(To_integer(vect_in)) after delay_ram;
			end if;
		end if;
		
	end process;
end arch_ram;
				

library ieee;
use ieee.std_logic_1164.all;
--use work.mypack.all;


entity Dflipflop is
	port( clk : in std_logic; addrin : in std_logic_vector(7 downto 0); addrout : out std_logic_vector(7 downto 0));
end Dflipflop;
			

			
architecture arch_reg of Dflipflop is
begin
	process
	begin
		wait on clk until clk ='1';
		addrout <= addrin;
	end process;
end arch_reg;

library ieee;
use ieee.std_logic_1164.all;

entity Latch is
	port( clk, en : in std_logic; addrin : in std_logic_vector(7 downto 0); addrout : out std_logic_vector(7 downto 0));
end Latch;

			
architecture arch_reg of Latch is
begin
	
	PROCESS(clk, en)

	BEGIN
		
		IF en = '1' THEN
			IF (clk'EVENT AND clk='1') THEN
				addrout <= addrin;
			END IF;
		ELSE
			addrout <= "ZZZZZZZZ";
		END IF;
	end process;
end arch_reg;

-- entite pour generer un signal d'horloge d'horloge de periode de 100 ns

library ieee;
use ieee.std_logic_1164.all;


entity gene_clock is
	generic (half_period : time := 100 ns);
	port (clock : out std_logic);
end gene_clock;

architecture arch_clock of gene_clock is
begin

	process
	begin
		clock <= '0', '1' after half_period;
		wait for 2*half_period;
	
	end process;
end arch_clock;


library ieee;
use ieee.std_logic_1164.all;

entity gene_control is

	port ( rd, wr, io_m, AEN : in std_logic;
		IOR, IOW, MEMR, MEMW : out std_logic);
end gene_control;

architecture arch_gene of gene_control is
begin
	IOR <= rd WHEN AEN ='0' AND IO_M = '1' ELSE 'Z';
	IOW <= wr WHEN AEN ='0' AND IO_M = '1' ELSE 'Z';
	MEMR <= rd WHEN AEN ='0' AND IO_M = '0' ELSE 'Z';
	MEMW <= wr WHEN AEN ='0' AND IO_M = '0' ELSE 'Z';

end arch_gene;


library ieee;
use ieee.std_logic_1164.all;

entity decoder_base is

	port ( adr : in std_logic_vector(1 downto 0); 
		csrom, csram1, csram2, csram3 : out std_logic);
end decoder_base;

architecture arch_decod of decoder_base is
begin
	csrom <= '1' WHEN  adr = "00" ELSE '0';
	csram1 <= '1' WHEN  adr = "10" ELSE '0';
	csram2 <= '1' WHEN  adr = "01" ELSE '0';
	csram3 <= '1' WHEN  adr = "11" ELSE '0';

end arch_decod;



library ieee;
use ieee.std_logic_1164.all;

entity decoder is

	port ( adr, io_m, aen : in std_logic;
		csram1, csram2, cs8257 : out std_logic);
end decoder;

architecture arch_decod of decoder is
begin
	csram1 <= '1' WHEN (IO_M ='0' OR aen='1') AND adr = '0' ELSE '0';
	csram2 <= '1' WHEN (IO_M ='0' OR aen='1') AND adr = '1' ELSE '0';
	cs8257 <= '1' WHEN IO_M ='1' AND adr = '0' ELSE '0';

end arch_decod;


