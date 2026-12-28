function Q10
%Q10 基础 MATLAB R2026b。比较 5×1 的 double 时刻（秒）与原始码筛选后的配对。
% SPDX-License-Identifier: Apache-2.0
    t = [1; 2; 3; 4; 7];
    a = [4; 2; 6; 8; -1];
    b = [4; -1; 6; 8; 9];
    first = t(a ~= -1);
    ok = (b ~= -1);
    second = t(ok);
    assert(isequal(first, [1; 2; 3; 4]), '第一次恰好与点序号相同。');
    assert(isequal(second, [1; 3; 4; 7]), '第二次应跳过 2 秒的故障帧。');
    assert(isequal(t(1:4), first), '截取前四个时刻仍会配错。');

    % 读取绘图对象的横纵坐标，核对每个有效点。
    figure
    p = plot(second,b(ok),'o');
    xlabel('采样时刻 (s)')
    ylabel('原始码')
    grid on
    points = [p.XData(:) p.YData(:)];
    assert(isequal(points, [1 4; 3 6; 4 8; 7 9]), '图上每一点都要与原帧一致。');

    % 变式只改时刻。最后一点相同也不能保证首点相同。
    t = [0; 1; 2; 3; 4];
    shifted = t(ok);
    assert(isequal(shifted, [0; 2; 3; 4]), '第一个有效点应在 0 秒。');
    fprintf('Q10_OK first=%s second=%s shifted=%s last=%s\n', ...
        mat2str(first.'), mat2str(second.'), mat2str(shifted.'), mat2str(points(end,:)));
end
