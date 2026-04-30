package lcd_timing_pkg;

    // =========================
    // Vertical timing
    // =========================
    localparam int V_BACK_PORCH  = 0;
    localparam int V_PULSE       = 4;
    localparam int V_ACTIVE      = 480;
    localparam int V_FRONT_PORCH = 45;

    // =========================
    // Horizontal timing
    // =========================
    localparam int H_BACK_PORCH  = 150;
    localparam int H_PULSE       = 50;
    localparam int H_ACTIVE      = 800;
    localparam int H_FRONT_PORCH = 150;

    // =========================
    // Full periods (ВАЖНО: включая pulse!)
    // =========================
    localparam int H_PERIOD = H_ACTIVE + H_BACK_PORCH + H_FRONT_PORCH + H_PULSE; 
    localparam int V_PERIOD = V_ACTIVE + V_BACK_PORCH + V_FRONT_PORCH + V_PULSE; 

    // =========================
    // Активная область границы
    // =========================
    localparam int H_START = H_BACK_PORCH + H_PULSE;
    localparam int H_END   = H_START + H_ACTIVE;

    localparam int V_START = V_BACK_PORCH + V_PULSE;
    localparam int V_END   = V_START + V_ACTIVE;

    // Frame Buffer data vin
    localparam int V_FB_PULSE  =  2;
    localparam int H_FB_PULSE  =  3;

    localparam int V_FB_PERIOD = V_ACTIVE + V_FB_PULSE;
    localparam int H_FB_PERIOD = H_ACTIVE + H_FB_PULSE;

    // =========================
    // Удобные типы
    // =========================
    localparam int X_W = $clog2(H_PERIOD);
    localparam int Y_W = $clog2(V_PERIOD);

endpackage