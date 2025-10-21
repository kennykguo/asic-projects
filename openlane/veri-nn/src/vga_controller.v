// asic-compatible vga controller
// generates 640x480@60hz timing with 160x120 resolution (4x4 pixel blocks)
// replaces fpga vga_adapter with synthesizable verilog
module vga_controller_asic (
    input wire clk,              // 50mhz input clock
    input wire rst_n,

    // pixel interface from drawing logic
    input wire [7:0] pixel_x,    // 160 pixel x coordinate
    input wire [6:0] pixel_y,    // 120 pixel y coordinate
    input wire [2:0] colour,     // 3-bit rgb color
    input wire plot,             // write enable for pixel

    // vga outputs
    output wire [7:0] vga_r,
    output wire [7:0] vga_g,
    output wire [7:0] vga_b,
    output wire vga_hsync,
    output wire vga_vsync,
    output wire vga_blank_n,
    output wire vga_sync_n,
    output wire vga_clk
);

    // generate 25mhz pixel clock (640x480@60hz)
    reg clk_25mhz;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            clk_25mhz <= 0;
        else
            clk_25mhz <= ~clk_25mhz;
    end

    assign vga_clk = clk_25mhz;

    // vga timing parameters for 640x480@60hz
    localparam H_VISIBLE = 640;
    localparam H_FRONT_PORCH = 16;
    localparam H_SYNC_PULSE = 96;
    localparam H_BACK_PORCH = 48;
    localparam H_TOTAL = 800;

    localparam V_VISIBLE = 480;
    localparam V_FRONT_PORCH = 10;
    localparam V_SYNC_PULSE = 2;
    localparam V_BACK_PORCH = 33;
    localparam V_TOTAL = 525;

    // counters
    reg [9:0] h_count;
    reg [9:0] v_count;

    // timing generation
    always @(posedge clk_25mhz or negedge rst_n) begin
        if (!rst_n) begin
            h_count <= 0;
            v_count <= 0;
        end else begin
            if (h_count == H_TOTAL - 1) begin
                h_count <= 0;
                if (v_count == V_TOTAL - 1)
                    v_count <= 0;
                else
                    v_count <= v_count + 1;
            end else begin
                h_count <= h_count + 1;
            end
        end
    end

    // sync pulses
    assign vga_hsync = ~((h_count >= H_VISIBLE + H_FRONT_PORCH) &&
                         (h_count < H_VISIBLE + H_FRONT_PORCH + H_SYNC_PULSE));
    assign vga_vsync = ~((v_count >= V_VISIBLE + V_FRONT_PORCH) &&
                         (v_count < V_VISIBLE + V_FRONT_PORCH + V_SYNC_PULSE));

    // display enable
    wire display_en = (h_count < H_VISIBLE) && (v_count < V_VISIBLE);
    assign vga_blank_n = display_en;
    assign vga_sync_n = 1'b0;  // not used in modern monitors

    // video memory (160x120 @ 3-bit color = 57600 bits = 7200 bytes)
    reg [2:0] video_mem [0:19199];  // 160*120 pixels

    // write to video memory
    wire [14:0] write_addr = pixel_y * 160 + pixel_x;
    always @(posedge clk) begin
        if (plot && pixel_x < 160 && pixel_y < 120) begin
            video_mem[write_addr] <= colour;
        end
    end

    // read from video memory for display
    // scale 160x120 to 640x480 (4x4 blocks)
    wire [7:0] display_x = h_count[9:2];  // divide by 4
    wire [6:0] display_y = v_count[9:2];  // divide by 4
    wire [14:0] read_addr = display_y * 160 + display_x;

    reg [2:0] pixel_colour;
    always @(posedge clk_25mhz) begin
        if (display_en && display_x < 160 && display_y < 120)
            pixel_colour <= video_mem[read_addr];
        else
            pixel_colour <= 3'b000;
    end

    // expand 3-bit color (1 bit per channel) to 8-bit per channel
    assign vga_r = display_en ? {8{pixel_colour[2]}} : 8'h00;
    assign vga_g = display_en ? {8{pixel_colour[1]}} : 8'h00;
    assign vga_b = display_en ? {8{pixel_colour[0]}} : 8'h00;

endmodule
