module sobelsim;
	//parameter HRES = 3840, VRES = 2400;
	parameter HRES = 60, VRES = 40;
	reg [11:0] i, j;
	reg clock, reset;
	reg [7:0] pixel0;
	reg [31:0] thresh;
	wire s0, s1, s2, s3, s4, s5, s6, s7;
	wire [21:0] sum;
	wire pixel;

	// One for each stage in the pipeline
	sobelpipe sobel0(clock, reset, i, j, pixel0, thresh, s0, sum);
	//sobelpipe sobel1(clock, reset, i, j, pixel1, thresh, s1, sum);
	//sobelpipe sobel2(clock, reset, i, j, pixel2, thresh, s2, sum);
	//sobelpipe sobel3(clock, reset, i, j, pixel3, thresh, s3, sum);
	//sobelpipe sobel4(clock, reset, i, j, pixel4, thresh, s4, sum);
	//sobelpipe sobel5(clock, reset, i, j, pixel5, thresh, s5, sum);
	//sobelpipe sobel6(clock, reset, i, j, pixel6, thresh, s6, sum);
	//sobelpipe sobel7(clock, reset, i, j, pixel7, thresh, s7, sum);

	initial begin
		$display("clock\treset\ti\tj\tsum\tpixel");
		$monitor("%0d\t%0b\t%0d\t%0d\t%0d\t%b", $time, reset, i, j, sum, pixel);
		reset = 1;
		clock = 0;
		thresh = 31'd1000000;
		i = 0; 
		j = 0;
		#1 reset = 0;
		#1000000 $finish;
	end

	always 
		#1 clock = ~clock;

	integer k;

	vcircle vc(
		.clk(clock), 
		.i(i),
		.j(j),
		.xpos(11'd20),
		.ypos(11'd20),
		.rad(11'd16),
		.inside(pixel));

	always @(posedge clock, reset) begin
		if (reset) begin
			i <= 12'b0;
			j <= 12'b0;
			//pixel0 <= 8'b0;
		end else if (i < HRES) begin
			//pixel0 <= i[7:0];
			//pixel0 <= {8{j[7:0]}};
			//pixel0 <= {8{j[3:0],i[3:0]}};
			pixel0 <= pixel ? 8'd255 : 8'd0;
			i <= i + 1;
		end else begin
			i <= 0;
			if (j < VRES)
				j <= j + 1;
			else
				j <= 0;
		end
	end

endmodule
