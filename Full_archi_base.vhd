
-- entite de test pour aller lire les donnees en rom et les ecrire en ram
library ieee;
use ieee.std_logic_1164.all;

entity test_archi_base is
end test_archi_base;

architecture arch_test of test_archi_base is

	component gene_clock 
		generic (half_period : time := 100 ns);
		port (clock : out std_logic);
	end component;

	component rom 
		port (cs, oe : in std_logic; addr : in std_logic_vector (6 downto 0);
			data: out std_logic_vector(7 downto 0));
	end component;

	component ram is
		port (cs, rd, wr : in std_logic; addr : in std_logic_vector (5 downto 0);
		data: inout std_logic_vector(7 downto 0));
	end component;

	component decoder_base is
		port ( adr : in std_logic_vector(1 downto 0); 
		csrom, csram1, csram2, csram3 : out std_logic);
	end component;

	COMPONENT Dflipflop is
		port( clk : in std_logic; addrin : in std_logic_vector(7 downto 0); addrout : out std_logic_vector(7 downto 0));
	end COMPONENT;
			
	component CPU_archi 
		port (clk, READY : IN std_logic; AD : INOUT std_logic_vector (7 downto 0); 
			A: out std_logic_vector (7 downto 0); WR,ALE, RD, IO_M : OUT std_logic);
	end component;
	signal clk, csrom, csram1, csram2, csram3, rd, wr, ale, ready, IO_M : std_logic := 'Z';
	signal D : std_logic_vector (7 downto 0) := (others => 'Z');
	signal Adr_buf : std_logic_vector(15 downto 0) := (others => 'Z');


	begin	
		ready <= '0';
		
		AD_CPU_LSB : Dflipflop 
		PORT MAP( ale, D, Adr_buf(7 DOWNTO 0));

		ram1 : ram 
			PORT MAP (csram1, RD, WR, Adr_buf(5 DOWNTO 0), D); 

		ram2 : ram 
			PORT MAP (csram2, RD, WR, Adr_buf(5 DOWNTO 0), D); 

		ram3 : ram 
			PORT MAP (csram3, RD, WR, Adr_buf(5 DOWNTO 0), D); 

		rom1 : rom 
			PORT MAP (csrom, RD, Adr_buf(6 DOWNTO 0), D); 

		decod : decoder_base 
			PORT MAP ( Adr_buf(15 downto 14), csrom, csram1, csram2, csram3);

		processeur : CPU_archi
			port map (clk, ready, D, Adr_buf(15 DOWNTO 8), wr, ale, rd, IO_M);
	
		gene_h : gene_clock
			port map (clk);
end arch_test;