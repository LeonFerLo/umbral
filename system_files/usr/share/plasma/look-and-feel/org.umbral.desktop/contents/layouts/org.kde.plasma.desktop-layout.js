// Umbral: distribución del escritorio tipo Windows 10
// Barra abajo, de borde a borde: menú inicio | apps ancladas y abiertas | bandeja | reloj | mostrar escritorio

var panel = new Panel;
panel.location = "bottom";
panel.height = 40;   // misma altura que la barra de Windows 10
try { panel.floating = false; } catch (e) { /* versiones sin esta propiedad */ }

// Menú inicio
var menu = panel.addWidget("org.kde.plasma.kickoff");
menu.currentConfigGroup = ["General"];
menu.writeConfig("icon", "start-here-kde-symbolic");

// Apps ancladas y abiertas (solo íconos, alineadas a la izquierda)
var tasks = panel.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", [
    "applications:org.kde.dolphin.desktop",
    "applications:org.mozilla.firefox.desktop"
]);

// Espacio flexible: empuja la bandeja y el reloj a la derecha
panel.addWidget("org.kde.plasma.panelspacer");

panel.addWidget("org.kde.plasma.systemtray");

var clock = panel.addWidget("org.kde.plasma.digitalclock");
clock.currentConfigGroup = ["Appearance"];
clock.writeConfig("showDate", true);
clock.writeConfig("dateDisplayFormat", "BelowTime");

// Botón de la esquina derecha, como en Windows
panel.addWidget("org.kde.plasma.showdesktop");

// Escritorio: íconos en carpeta, sin widgets extra
var desktops = desktopsForActivity(currentActivity());
for (var i = 0; i < desktops.length; i++) {
    var d = desktops[i];
    d.wallpaperPlugin = "org.kde.image";
}
