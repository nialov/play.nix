# Monitor utility functions for display configuration
#
# Provides reusable patterns for working with monitor specifications
# including resolution handling, layout calculations, and primary detection.
#
{ lib }:

{
  monitors = {
    # Count monitors marked as primary (for validation)
    countPrimary = monitors: lib.length (lib.filter (m: m.primary) monitors);

    # Get effective height accounting for rotation
    effectiveHeight =
      monitor:
      if (monitor.transform == 1 || monitor.transform == 3) then monitor.width else monitor.height;

    # Get effective width accounting for rotation
    effectiveWidth =
      monitor:
      if (monitor.transform == 1 || monitor.transform == 3) then monitor.height else monitor.width;

    # Get all enabled monitors from a list
    filterEnabled = monitors: lib.filter (m: m.enabled) monitors;

    # Find a monitor by its name
    findByName = name: monitors: lib.findFirst (m: m.name == name) null monitors;

    # Find the primary monitor from a list
    findPrimary = monitors: lib.findFirst (m: m.primary) null monitors;

    # Get default display values from primary monitor
    #
    # Returns: Attrset { width, height, refreshRate, vrr, hdr }
    getDefaults =
      monitors:
      let
        primary = lib.findFirst (m: m.primary) null monitors;
        toInt = v: if builtins.isInt v then v else builtins.ceil v;
      in
      {
        width = if primary != null then primary.width else 1920;
        height = if primary != null then primary.height else 1080;
        refreshRate = if primary != null then toInt primary.refreshRate else 60;
        vrr = if primary != null then primary.vrr else false;
        hdr = if primary != null then primary.hdr else false;
      };

    # Check if monitor is in portrait mode
    isPortrait = monitor: monitor.transform == 1 || monitor.transform == 3;

    # Format monitor position as string
    toPositionStr = monitor: "${toString monitor.x}x${toString monitor.y}";

    # Format monitor resolution and refresh rate as string
    toResolutionStr =
      monitor: "${toString monitor.width}x${toString monitor.height}@${toString monitor.refreshRate}";

    # Calculate maximum height among all enabled monitors (scaled)
    totalHeight =
      monitors:
      lib.foldl' (
        acc: m: lib.max acc (if m.enabled then builtins.ceil (m.height / m.scale) else 0)
      ) 0 monitors;

    # Calculate total width of all enabled monitors (scaled)
    totalWidth =
      monitors:
      lib.foldl' (acc: m: acc + (if m.enabled then builtins.ceil (m.width / m.scale) else 0)) 0 monitors;
  };
}
