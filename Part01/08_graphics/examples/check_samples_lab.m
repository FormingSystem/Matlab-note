function check_samples_lab(folder)
% 复验 8.4 的清单切换、运行和图窗读数。指定新目录可导出 18 张整窗图。
% SPDX-License-Identifier: Apache-2.0
    if nargin==0, folder = ''; end
    check_graphics_frame(folder,@samples_lab,'samples84.m','g84',18,@checkPanels)
    fprintf('SAMPLES_LAB_OK sections=18\n')
end

function checkPanels(n,a,p)
    assert(isscalar(a) && strcmp(a.YLabel.String,'电流 (mA)'))
    assert(isequal(a.XTick,p.XLim(1):p.XLim(2)))
    lines = flipud(findobj(a,'Type','line'));
    first = lines(1);
    assert(isequal(first.Color,[0 0 1]) && strcmp(first.Marker,'o'))
    % 数一数能画出来的圆圈和线段。缺测项两侧都不能连线。
    circles = [3 3 4 4 4 5 4 3 2 2 4 4 2 4 4 4 4 3];
    edges = [0 2 3 2 3 4 3 0 1 1 3 0 0 2 0 3 3 0];
    valid = isfinite(first.YData);
    pairs = nnz(valid(1:end-1) & valid(2:end));
    if strcmp(first.LineStyle,'none'), pairs = 0; end
    assert(nnz(valid)==circles(n) && pairs==edges(n))
    for k = 1:numel(lines)
        x = lines(k).XData;
        y = lines(k).YData;
        assert(all(x>=a.XLim(1) & x<=a.XLim(2)))
        assert(all(isnan(y) | (y>=a.YLim(1) & y<=a.YLim(2))))
    end
    if ismember(n,[1:8 17])
        assert(isscalar(lines))
        return
    end
    assert(numel(lines)==2 && isequal(lines(2).Color,[1 0 0]))
    x = lines(2).XData;
    y = lines(2).YData;
    switch n
        case 13
            assert(strcmp(lines(2).Marker,'x') && isequal(x,[1 7]))
        case 16
            assert(strcmp(lines(2).Marker,'none') && strcmp(lines(2).LineStyle,'--'))
        otherwise
            assert(strcmp(lines(2).Marker,'diamond') && strcmp(lines(2).LineStyle,'none'))
            if n==15
                % 保存两对坐标，只有 3 ms 处有菱形。
                assert(isequal(x,[3 9]) && isequaln(y,[5 NaN]))
            elseif n==18
                assert(isequal([x y],[1 3]))
            end
    end
end
