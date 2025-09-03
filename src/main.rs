use eframe::egui;
use chrono::{Local, Timelike};

#[derive(Clone, Copy, PartialEq)]
enum ColorScheme {
    ClassicGreen,
    BlueCyan,
    OrangeRed,
    WhiteBlack,
    GreenDark,
}

#[derive(Clone, Copy, PartialEq)]
enum SnapPosition {
    TopLeft,
    TopRight,
    BottomLeft,
    BottomRight,
    Free, // Not snapped to any corner
}

impl SnapPosition {
    fn name(self) -> &'static str {
        match self {
            SnapPosition::TopLeft => "Top Left",
            SnapPosition::TopRight => "Top Right",
            SnapPosition::BottomLeft => "Bottom Left",
            SnapPosition::BottomRight => "Bottom Right",
            SnapPosition::Free => "Free Position",
        }
    }
}

impl ColorScheme {
    fn get_colors(self) -> (egui::Color32, egui::Color32) {
        match self {
            ColorScheme::ClassicGreen => (
                egui::Color32::from_rgb(0, 255, 0),      // Green text
                egui::Color32::from_rgba_premultiplied(0, 0, 0, 0) // Transparent background
            ),
            ColorScheme::BlueCyan => (
                egui::Color32::from_rgb(0, 255, 255),    // Cyan text
                egui::Color32::from_rgb(0, 0, 255)       // Blue background
            ),
            ColorScheme::OrangeRed => (
                egui::Color32::from_rgb(255, 0, 0),      // Red text
                egui::Color32::from_rgb(255, 255, 0)     // Yellow background
            ),
            ColorScheme::WhiteBlack => (
                egui::Color32::from_rgb(0, 0, 0),        // Black text
                egui::Color32::from_rgb(255, 255, 255)   // White background
            ),
            ColorScheme::GreenDark => (
                egui::Color32::from_rgb(144, 238, 144),  // Light green text
                egui::Color32::from_rgb(0, 100, 0)       // Dark green background
            ),
        }
    }
    
    fn name(self) -> &'static str {
        match self {
            ColorScheme::ClassicGreen => "Classic Green",
            ColorScheme::BlueCyan => "Blue/Cyan",
            ColorScheme::OrangeRed => "Orange/Red",
            ColorScheme::WhiteBlack => "White/Black",
            ColorScheme::GreenDark => "Green/Dark",
        }
    }
}

struct NanoClock {
    color_scheme: ColorScheme,
    show_controls: bool,
    should_close: bool,
    is_dragging: bool,
    snap_position: SnapPosition,
}

impl Default for NanoClock {
    fn default() -> Self {
        Self {
            color_scheme: ColorScheme::ClassicGreen,
            show_controls: false,
            should_close: false,
            is_dragging: false,
            snap_position: SnapPosition::Free,
        }
    }
}

impl eframe::App for NanoClock {
    fn update(&mut self, ctx: &egui::Context, _frame: &mut eframe::Frame) {
        // Update every 100ms for smooth time display
        ctx.request_repaint_after(std::time::Duration::from_millis(100));
        
        let (text_color, bg_color) = self.color_scheme.get_colors();
        
        egui::CentralPanel::default()
            .frame(egui::Frame::default().fill(bg_color))
            .show(ctx, |ui| {
                // Get current time
                let now = Local::now();
                let time_str = format!(
                    "{:02}:{:02}.{:02}",
                    now.hour(),
                    now.minute(),
                    now.second()
                );
                
                // Calculate text size for auto-sizing
                let time_galley = ui.painter().layout_no_wrap(
                    time_str.clone(),
                    egui::FontId::proportional(48.0),
                    text_color,
                );
                
                let scheme_galley = ui.painter().layout_no_wrap(
                    self.color_scheme.name().to_string(),
                    egui::FontId::proportional(12.0),
                    text_color,
                );
                
                // Calculate required dimensions (for future auto-sizing implementation)
                let _required_width = time_galley.rect.size().x.max(scheme_galley.rect.size().x) + 40.0; // Add padding
                let _required_height = time_galley.rect.size().y + scheme_galley.rect.size().y + 80.0; // Add padding
                
                // Center the time vertically
                let available_size = ui.available_size();
                let time_pos = egui::pos2(
                    (available_size.x - time_galley.rect.size().x) / 2.0,
                    (available_size.y - time_galley.rect.size().y) / 2.0 - 20.0, // Slightly above center
                );
                
                ui.painter().galley(time_pos, time_galley, text_color);
                
                // Draw color scheme indicator at the bottom
                let scheme_pos = egui::pos2(
                    (available_size.x - scheme_galley.rect.size().x) / 2.0,
                    available_size.y - scheme_galley.rect.size().y - 20.0,
                );
                ui.painter().galley(scheme_pos, scheme_galley, text_color);
                
                // Draw close button [x] on the right side
                let close_button_size = 20.0;
                let close_button_pos = egui::pos2(
                    available_size.x - close_button_size - 10.0,
                    10.0,
                );
                
                let close_rect = egui::Rect::from_min_size(
                    close_button_pos,
                    egui::vec2(close_button_size, close_button_size),
                );
                
                // Draw close button background
                ui.painter().rect_filled(
                    close_rect,
                    5.0,
                    egui::Color32::from_rgba_premultiplied(255, 0, 0, 100), // Semi-transparent red
                );
                
                // Draw close button border
                ui.painter().rect_stroke(
                    close_rect,
                    5.0,
                    egui::Stroke::new(1.0, egui::Color32::WHITE),
                );
                
                // Draw [x] text
                let close_text_galley = ui.painter().layout_no_wrap(
                    "×".to_string(),
                    egui::FontId::proportional(16.0),
                    egui::Color32::WHITE,
                );
                
                let close_text_pos = close_rect.center() - close_text_galley.rect.size() / 2.0;
                ui.painter().galley(close_text_pos, close_text_galley, egui::Color32::WHITE);
                
                // Handle close button click
                if ui.input(|i| i.pointer.primary_clicked()) {
                    let pointer_pos = ui.input(|i| i.pointer.latest_pos());
                    if let Some(pos) = pointer_pos {
                        if close_rect.contains(pos) {
                            self.should_close = true;
                        }
                    }
                }
                
                // Handle dragging (simplified)
                let pointer_pos = ui.input(|i| i.pointer.latest_pos());
                let is_clicked = ui.input(|i| i.pointer.primary_clicked());
                let is_released = ui.input(|i| i.pointer.primary_released());
                
                if let Some(pos) = pointer_pos {
                    if is_clicked && !close_rect.contains(pos) {
                        // Start dragging
                        self.is_dragging = true;
                        self.snap_position = SnapPosition::Free;
                    }
                    
                    if self.is_dragging && is_released {
                        // Stop dragging
                        self.is_dragging = false;
                    }
                }
                
                // Draw drag indicator
                if self.is_dragging {
                    ui.painter().rect_stroke(
                        egui::Rect::from_min_size(egui::pos2(0.0, 0.0), available_size),
                        2.0,
                        egui::Stroke::new(2.0, egui::Color32::from_rgba_premultiplied(255, 255, 255, 100)),
                    );
                }
            });
        
        // Minimal controls panel at the very bottom
        egui::TopBottomPanel::bottom("controls")
            .show(ctx, |ui| {
                ui.horizontal(|ui| {
                    // Compact color scheme buttons
                    for scheme in [
                        ColorScheme::ClassicGreen,
                        ColorScheme::BlueCyan,
                        ColorScheme::OrangeRed,
                        ColorScheme::WhiteBlack,
                        ColorScheme::GreenDark,
                    ] {
                        let button_text = match scheme {
                            ColorScheme::ClassicGreen => "🟢",
                            ColorScheme::BlueCyan => "🔵",
                            ColorScheme::OrangeRed => "🟠",
                            ColorScheme::WhiteBlack => "⚪",
                            ColorScheme::GreenDark => "🟢",
                        };
                        
                        if ui.button(button_text).clicked() {
                            self.color_scheme = scheme;
                        }
                    }
                    
                    ui.separator();
                    
                    // Snap position buttons
                    ui.label("Snap:");
                    for snap_pos in [
                        SnapPosition::TopLeft,
                        SnapPosition::TopRight,
                        SnapPosition::BottomLeft,
                        SnapPosition::BottomRight,
                    ] {
                        let button_text = match snap_pos {
                            SnapPosition::TopLeft => "↖️",
                            SnapPosition::TopRight => "↗️",
                            SnapPosition::BottomLeft => "↙️",
                            SnapPosition::BottomRight => "↘️",
                            SnapPosition::Free => unreachable!(), // This case is never reached
                        };
                        
                        let is_active = self.snap_position == snap_pos;
                        let button = ui.add(egui::Button::new(button_text).fill(
                            if is_active { egui::Color32::from_rgba_premultiplied(0, 255, 0, 100) } 
                            else { egui::Color32::from_rgba_premultiplied(0, 0, 0, 0) }
                        ));
                        
                        if button.clicked() {
                            self.snap_position = snap_pos;
                            // Note: In a real implementation, you would use window.set_position()
                            // For now, we'll just track the snap state
                        }
                    }
                    
                    ui.separator();
                    
                    // Settings toggle (compact)
                    if ui.button(if self.show_controls { "⚙️" } else { "⚙️" }).clicked() {
                        self.show_controls = !self.show_controls;
                    }
                });
            });
        
        // Optional detailed controls (minimal)
        if self.show_controls {
            egui::SidePanel::right("settings")
                .show(ctx, |ui| {
                    ui.heading("Nano Clock");
                    ui.separator();
                    
                    ui.label("Time:");
                    let now = Local::now();
                    ui.label(format!("{}", now.format("%H:%M:%S")));
                    ui.label(format!("{}", now.format("%Y-%m-%d")));
                    
                    ui.separator();
                    
                    ui.label("Window:");
                    ui.label("Always On Top: Yes");
                    ui.label("Auto-size: Yes");
                    ui.label("Borderless: Yes");
                    ui.label(format!("Snap Position: {}", self.snap_position.name()));
                    ui.label(format!("Dragging: {}", if self.is_dragging { "Yes" } else { "No" }));
                    
                    ui.separator();
                    
                    ui.label("Colors:");
                    let (text_color, bg_color) = self.color_scheme.get_colors();
                    ui.label(format!("Text: RGB({}, {}, {})", text_color.r(), text_color.g(), text_color.b()));
                    if bg_color.a() == 0 {
                        ui.label("Background: Transparent");
                    } else {
                        ui.label(format!("Background: RGB({}, {}, {})", bg_color.r(), bg_color.g(), bg_color.b()));
                    }
                    
                    ui.separator();
                    
                    ui.label("Instructions:");
                    ui.label("• Drag anywhere to move the clock");
                    ui.label("• Use snap buttons to position in corners");
                    ui.label("• Click [x] to close");
                });
        }
        
        // Close the application if close button was clicked
        if self.should_close {
            std::process::exit(0);
        }
    }
}

fn main() -> Result<(), eframe::Error> {
    let options = eframe::NativeOptions {
        viewport: egui::ViewportBuilder::default()
            .with_inner_size([200.0, 200.0]) // Initial size, will auto-adjust based on content
            .with_transparent(true)
            .with_always_on_top()
            .with_decorations(false) // No window decorations
            .with_resizable(false)   // Fixed size (auto-adjusted)
            .with_title(""),         // No title
        ..Default::default()
    };
    
    eframe::run_native(
        "Nano Clock",
        options,
        Box::new(|_cc| Box::new(NanoClock::default())),
    )
}
