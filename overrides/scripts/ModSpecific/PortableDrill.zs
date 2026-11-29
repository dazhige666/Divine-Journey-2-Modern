// Portable Drill: 2 Core Sample Drill, 1 LV Capacitor, 1 MV Wire Connector,
// 3 Steel Scaffolding, 2 Steel Fence.

recipes.remove(<portabledrill:portable_drill>);
recipes.addShaped(<portabledrill:portable_drill>, [
  [<immersiveengineering:metal_device1:7>, <immersiveengineering:metal_decoration1:1>, <immersiveengineering:metal_device1:7>],
  [<immersiveengineering:metal_decoration1:0>, <immersiveengineering:metal_device0:0>, <immersiveengineering:metal_decoration1:0>],
  [<immersiveengineering:metal_decoration1:1>, <immersiveengineering:connector:2>, <immersiveengineering:metal_decoration1:1>]
]);

print("ENDING PortableDrill.zs");
