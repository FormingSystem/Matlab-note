% 定位销的几何距离和显示位移。输入均为已经通过协议检查的码值。
codes = [1 3 5];
height_mm = 4;

% 水平标定与几何距离使用原始位移。高度由调用者传入。
offset = @(x) (3.*x-3)./2;
distanceAt = @(x,h) sqrt(offset(x).^2 + h.^2);
displayPos = @(u) min(max(u,-2),4);

offset_mm = offset(codes);
distance_mm = distanceAt(codes,height_mm);
shown_mm = displayPos(offset_mm);

% 每一列对应一次输入。分号把等长的行向量上下拼接。
disp('从上到下依次是码值、水平位移、距离、显示位移。长度单位为 mm。')
result = [codes; offset_mm; distance_mm; shown_mm]
