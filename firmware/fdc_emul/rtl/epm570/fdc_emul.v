//------------------------------------------------------------
// FDC Emul Top Level
//------------------------------------------------------------
// FD1793_1818VG93 project Core by HRDY (https://github.com/demyanenko-d/FD1793_1818VG93)
// Hardware SCH & PCB by Solegstar 20261026

`default_nettype none

module fdc_emul (
	
	// clocks
	input wire         clk,
	input wire         FDC_CLK,
	
	// debug signals
	input 	wire	miso,
	output	wire	mosi,
	output	wire	scki,
	output	wire	cs,
	output	wire	reset,

	// cpu signals
	input	wire [1:0] 	FDC_A,
	inout	wire [7:0]	FDC_DATA,
	input	wire			FDC_nWR,
	input	wire			FDC_nRD,
	output wire			nOE_245,
	output wire			DIR_245,

	// decoded ports
	input wire			FDC_nCS,
	input wire			FDC_nRES,
	input	wire			FDC_nDDEN,

	// physical floppy signals
	input	wire			FDC_RDY,
	inout	wire			FDC_WF_DE,
	input	wire			FDC_HRDY,
	output wire			FDC_DRQ,
	output wire			FDC_INTRQ,
	output wire			FDC_TR43,
	input	wire			FDC_RCLK,
	input	wire			FDC_nRAWR,
	output wire			FDC_HLD,
	output wire			FDC_RSTB,
	output wire			FDC_SL,	// EARLY (SL)
	output wire			FDC_SR,	// LATE	(SR)
	input	wire			FDC_WPRT,
	input	wire			FDC_TR00,
	input	wire			FDC_INDEX,
	output wire			FDC_WG,
	output wire			FDC_WR_DATA,
	output wire			FDC_STEP,
	output wire			FDC_DIR
);



// CLK 16MHz
//reg				clk_16;
//
//
//always @( posedge clk )
//begin
//	clk_16 <= ~clk_16;
//end

// CLK 8MHz
//reg				clk_8;
//
//always @( posedge clk_16 )
//begin
//	clk_8 <= ~clk_8;
//end


// debug

assign mosi = FDC_nRAWR;
assign scki = FDC_RCLK;
assign cs = FDC_TR00;
assign reset = FDC_HLD;

// data output
assign nOE_245 = FDC_nCS;
assign DIR_245 = FDC_nRD;

//FD1793 Core by HRDY
vg93_top U1 (
	.SYSCLK (clk),			// system clock, >= 8 x CLK, from the oscillator of CLK and RCLK
									// CLK: controller clock, 1 MHz (2 MHz on turbo boards). IMPORTANT: it must be a square wave (50 % duty). As on
									// the chip, the MFM write window is the CLK low phase: a WD pulse lasts exactly as long as CLK is low (500 ns at
									// 1 MHz; a 30 / 70 % CLK gives 300 or 700 ns). FM: one CLK period (1 us), any duty. With SYSCLK from another
									// oscillator the WD length is also rounded to SYSCLK periods (+-62 ns at 16 MHz).
	.CLK (FDC_CLK),
	.MR_n (FDC_nRES),			// master reset, active low
    // host bus
	.CS_n (FDC_nCS),			// chip select, active low
	.RE_n (FDC_nRD),			// read enable, active low
	.WE_n (FDC_nWR),			// write enable, active low
	.A (FDC_A),					// register: 0 status / command, 1 track, 2 sector, 3 data
	.DAL (FDC_DATA),			// data bus, true polarity (FD1793)
	.DRQ (FDC_DRQ),				// data request, active high, open drain
	.INTRQ (FDC_INTRQ),		// interrupt request, active high, open drain
    // drive
	.STEP (FDC_STEP),			// step pulse, active high
	.DIRC (FDC_DIR),			// direction: 1 = step in
	.EARLY (FDC_SL),			// write precompensation: write early, active high
	.LATE (FDC_SR),				// write precompensation: write late, active high
	.HLD (FDC_HLD),				// head load, active high
	.TG43 (FDC_TR43),			// track greater than 43, active high
	.WG (FDC_WG),				// write gate, active high
	.WD (FDC_WR_DATA),			// write data pulses, active high; combinational (as on the chip): register it before
									// an FPGA pin, its glitches at the SYSCLK edges are real pulses for a drive
	.RG (FDC_RSTB),				// read gate (data separator sync), active high
	.RCLK (FDC_RCLK),			// read clock from the data separator
	.RAWREAD_n (FDC_nRAWR),	// raw read pulses from the drive, active low
	.READY (FDC_RDY),			// drive ready, active high
	.TR00_n (FDC_TR00),		// track 00, active low
	.IP_n (FDC_INDEX),			// index pulse, active low
	.WPRT_n (FDC_WPRT),		// write protect, active low
	.WF_n_VFOE_n (FDC_WF_DE),	// input /WF (write fault), output /VFOE (separator enable, open drain); active low
	.HLT (FDC_HRDY),			// head load timing (head engaged), active high
	.TEST_n (1'b1),			// test (no step rate delay), active low
	.DDEN_n (FDC_nDDEN)				// double density: 0 = MFM, 1 = FM
);

endmodule
