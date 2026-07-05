// ============================================================
// config.scad — Lab Rax system constants + global parameters
//
// The "System constants" section must NOT be modified: these values
// define mechanical compatibility with the Lab Rax 10" rack system
// (The DIY Life / Michael Klements).
// ============================================================

// --- Lab Rax system constants ---
RACK_U               = 44.45;    // height of 1U [mm] (rack standard)
MOUNT_HOLE_SPACING_X = 236.525;  // horizontal mounting-hole spacing, center-to-center [mm]
RACK_CLEARANCE_W     = 222;      // clear width between rack posts [mm]
MOUNT_HOLE_D         = 6;        // M6 mounting screw diameter (clearance added separately) [mm]
// Vertical positions of the 3 mounting holes within one U, measured
// from the bottom edge of the U (spec gaps: 6.35 / 15.875 / 15.875 / 6.35)
HOLE_PATTERN_1U      = [6.35, 6.35 + 15.875, 6.35 + 2*15.875];
PANEL_T_DEFAULT      = 3;        // default panel thickness [mm]

// --- Project-level decisions ---
PANEL_W        = 250;  // total panel width including mounting ears [mm]
                       // (236.525 hole spacing + ~6.74 mm margin per side)
MAX_U          = 5;    // maximum panel height [U]
BUILD_PLATE_XY = 256;  // printer build plate (Bambu Lab A1) [mm]

// --- Global parameters ---
hole_clearance = 0.3;  // global hole diameter clearance [mm]
EPS            = 0.01; // epsilon for negative volumes (avoids z-fighting
                       // and non-manifold results in boolean operations)
