function check_graphics_review_lab(folder)
% 逐一检查章末的选择、运行回调与读图依据。传入新目录导出全部整窗。
% SPDX-License-Identifier: Apache-2.0
    if nargin<1, folder = ''; end
    check_graphics_frame(folder,@graphics_review_lab,'review87.m','g8r',16,@checkPanels)
    fprintf('GRAPHICS_REVIEW_LAB_OK sections=16\n')
end

function checkPanels(n,axesList,panels)
    assert(numel(axesList)==1+ismember(n,[5 6 13:16]))
    for p = panels(:).'
        ax = axesList([axesList.UserData]==p.Tile);
        assert(strcmp(ax.YLabel.String,'电流 (mA)'))
        assert(strcmp(ax.TickDir,'out'))
        assert(isequal(ax.XTick,p.XLim(1):p.XLim(2)))
    end
    if isscalar(axesList)
        if ismember(n,[1 11])
            assert(strcmp(axesList.XLabel.String,'时间 (s)'))
        else
            assert(strcmp(axesList.XLabel.String,'时间 (ms)'))
        end
        lines = flipud(findobj(axesList,'Type','line'));
        h = lines(1);
        switch n
            case 1
                assert(strcmp(h.Marker,'o') && strcmp(lines(2).Marker,'x'))
                assert(isequaln(h.YData,[5 NaN 3]) && isequal(lines(2).YData,[2 7 3]))
                assert(isequal(h.XData,[0 1 4]) && isequal(h.XData,lines(2).XData))
            case 2
                assert(h.LineWidth==2 && isequal(diff(h.XData),[2 3]))
            case 3
                assert(isequal([lines.YData],[1 6 7 3]))
            case 4
                assert(isscalar(lines) && isequal(h.YData,[1 5 3]))
            case {7,8}
                middle = 6;
                if n==8, middle = 5; end
                assert(h.XData(2)==2 && h.YData(2)==middle && h.YData(end)==3)
            case {9,10}
                ok = isfinite(h.YData);
                assert(isequal(h.XData(ok),[0 3 6]) && isequal(h.YData(ok),[2 8 5]))
                segments = 2;
                if n==10, segments = 1; end
                assert(nnz(ok(1:end-1) & ok(2:end))==segments)
            case {11,12}
                assert(isequal(h.XData,[0 2 5]))
        end
        return
    end
    top = axesList([axesList.UserData]==1);
    bottom = axesList([axesList.UserData]==2);
    assert(top.Position(2)>bottom.Position(2)+bottom.Position(4))
    assert(isequal(top.Position([1 3]),bottom.Position([1 3])))
    a = flipud(findobj(top,'Type','line'));
    b = flipud(findobj(bottom,'Type','line'));
    if n==5
        assert(isempty(a) && isscalar(b) && isequal(b.YData,[4 6 8]))
        return
    end
    assert(strcmp(a(1).Marker,'o') && strcmp(b(1).Marker,'square'))
    if n==6
        assert(isequal(a.YData,[4 6 8]) && isequal(b.YData,[1 5 3]))
        return
    end
    % 上下图采用同一时间轴。估计和越限标记不能改写原来缺测的位置。
    assert(isequal(a(1).XData,[0 2 3 6 8]) && isequal(b(1).XData,a(1).XData))
    assert(isequaln(b(1).YData,[5 7 0 NaN 4]))
    if n==16
        assert(isequaln(a(1).YData,[2 8 NaN 5 9]))
    else
        assert(isequaln(a(1).YData,[2 NaN 8 5 9]))
    end
    if n==13
        assert(isscalar(a) && isscalar(b))
        return
    end
    assert(numel(a)==2 && numel(b)==2)
    assert(strcmp(a(2).LineStyle,'none') && strcmp(b(2).LineStyle,'none'))
    points = [a(2).XData a(2).YData b(2).XData b(2).YData];
    if n==15
        assert(strcmp(a(2).Marker,'x') && strcmp(b(2).Marker,'x'))
        assert(isequal(points,[3 8 2 7]))
    else
        assert(strcmp(a(2).Marker,'diamond') && strcmp(b(2).Marker,'diamond'))
        expected = [2 6 6 2.4];
        if n==16, expected = [3 7.25 6 2.4]; end
        assert(all(abs(points-expected)<1e-12))
    end
end
