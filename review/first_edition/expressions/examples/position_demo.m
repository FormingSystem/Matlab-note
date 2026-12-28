% 码值已经通过协议检查。位移、距离和高度的单位均为 mm。
codes = [1 3 5];
height_mm = 4;
offset = @(x) (3.*x-3)./2;
distanceAt = @(x,h) sqrt(offset(x).^2 + h.^2);
displayPos = @(u) min(max(u,-2),4);
offset_mm = offset(codes);
distance_mm = distanceAt(codes,height_mm);
shown_mm = displayPos(offset_mm);
disp('从上到下依次是码值、水平位移、距离、显示位移。长度单位为 mm。')
result = [codes; offset_mm; distance_mm; shown_mm]
