function check_layers_lab(folder)
% 核对 8.3 清单、实际回显、图例顺序与各格坐标。传新目录可导出整窗。
% SPDX-License-Identifier: Apache-2.0
    if nargin==0, folder = ''; end
    check_graphics_frame(folder,@layers_lab,'layers83.m','g83',19,@checkPanels)
    fprintf('LAYERS_LAB_OK sections=19\n')
end

function checkPanels(n,targets,panels)
    assert(numel(targets)==1+ismember(n,[10 11 12 19]))
    yname = '电压 (V)';
    if n>=18, yname = '电流 (mA)'; end
    if numel(targets)==2
        top = targets([targets.UserData]==1);
        bottom = targets([targets.UserData]==2);
        assert(top.Position(2)>bottom.Position(2)+bottom.Position(4))
        assert(isequal(top.Position([1 3]),bottom.Position([1 3])))
    end
    for p = panels(:).'
        a = targets([targets.UserData]==p.Tile);
        assert(strcmp(a.YLabel.String,yname))
        lines = flipud(findobj(a,'Type','line'));
        for j = 1:numel(lines)
            h = lines(j);
            % 只有【16】故意让最后一帧超出可见横轴。保留原数据和线段裁切。
            outside = h.XData<a.XLim(1) | h.XData>a.XLim(2);
            if n==16
                assert(isequal(outside,[false false true]) && strcmp(h.Clipping,'on'))
            else
                assert(~any(outside))
            end
            assert(all(h.YData>=a.YLim(1) & h.YData<=a.YLim(2)))
        end
        if ~isempty(p.Legend)
            g = a.Legend;
            % 【06】与【07】图例文字相同，第一项却分别对应红色方块和蓝色圆圈。
            if n==6
                assert(strcmp(lines(p.LegendOrder(1)).Marker,'square'))
            elseif n==7
                assert(strcmp(lines(p.LegendOrder(1)).Marker,'o'))
            elseif n==9
                assert(numel(g.String)==2 && numel(lines)==3)
            end
        end
    end
end
