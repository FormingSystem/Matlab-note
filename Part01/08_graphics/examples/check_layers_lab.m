function check_layers_lab(folder)
% 核对 8.3 清单、实际回显、图例顺序与各格坐标。传新目录可导出整窗。
% SPDX-License-Identifier: Apache-2.0
    if nargin==0, folder = ''; end
    if ~isempty(folder)
        assert(~isfolder(folder) && ~isfile(folder),'请指定尚未使用的导出目录。')
        mkdir(folder)
    end
    before = findall(groot,'Type','figure');
    fig = layers_lab(1,'off');
    cleanup = onCleanup(@() delete(fig));
    pick = findobj(fig,'Tag','section');
    button = findobj(fig,'Tag','run');
    source = findobj(fig,'Tag','source');
    out = findobj(fig,'Tag','output');
    status = findobj(fig,'Tag','status');
    footer = findobj(fig,'Tag','check');
    prompt = footer.Text;
    assert(numel(pick.Items)==19 && strcmp(button.Text,'2　运行本例'))
    for n = 1:numel(pick.Items)
        [code,response,panels] = layers_case(n);
        pick.Value = n;
        pick.ValueChangedFcn(pick,[]);
        assert(startsWith(pick.Items{n},sprintf('【%02d】',n)))
        assert(strcmp(source.Text,code) && strcmp(status.Text,'等待运行'))
        assert(isempty(out.Text) && strcmp(footer.Text,prompt))
        assert(isempty(findall(fig,'Tag','result')) && isempty(findall(fig,'Type','axes')))
        assert(isempty(findall(fig,'Type','legend')))
        checkText(code,9)
        checkText(response,4)
        button.ButtonPushedFcn(button,[]);
        if ismember(n,[6 9 12 16]), button.ButtonPushedFcn(button,[]); end
        assert(strcmp(source.Text,code) && strcmp(out.Text,response))
        assert(startsWith(footer.Text,'读图') && strcmp(status.Text,'已运行'))
        checkPanels(fig,n,panels)
        if ~isempty(folder)
            saveWindow(fig,fullfile(folder,sprintf('g83_%02d.png',n)),n)
        end
    end
    clear cleanup
    after = findall(groot,'Type','figure');
    assert(numel(after)==numel(before) && all(isgraphics(before,'figure')))
    fprintf('LAYERS_LAB_OK sections=19\n')
end

function checkText(block,rows)
    lines = splitlines(block);
    assert(numel(lines)<=rows,'清单或回显超出图窗行数。')
    for j = 1:numel(lines)
        txt = lines{j};
        assert(numel(txt)+nnz(double(txt)>255)<=52,'请检查图窗行尾。')
    end
end

function checkPanels(fig,n,panels)
    targets = findall(fig,'Type','axes');
    assert(numel(targets)==numel(panels))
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
        assert(isscalar(a) && isequal(a.XLim,p.XLim) && isequal(a.YLim,p.YLim))
        assert(strcmp(a.YLabel.String,yname))
        if isscalar(panels)
            assert(strcmp(a.XLabel.String,'时间 (ms)'))
        end
        lines = flipud(findobj(a,'Type','line'));
        assert(numel(lines)==numel(p.Curves))
        for j = 1:numel(lines)
            h = lines(j);
            c = p.Curves(j);
            assert(h.UserData==j && strcmp(h.Tag,'sample'))
            for name = {'XData','YData','Color','LineStyle','Marker','DisplayName'}
                key = name{1};
                assert(isequal(h.(key),c.(key)), ...
                    '清单 %02d 第 %d 格第 %d 条曲线的 %s 不符。',n,p.Tile,j,key)
            end
            assert(h.LineWidth==1.8 && h.MarkerSize==10)
            assert(c.LineWidth==0.5 && c.MarkerSize==6)
            % 只有【16】故意让最后一帧超出可见横轴。保留原数据和线段裁切。
            outside = h.XData<a.XLim(1) | h.XData>a.XLim(2);
            if n==16
                assert(isequal(outside,[false false true]) && strcmp(h.Clipping,'on'))
            else
                assert(~any(outside))
            end
            assert(all(h.YData>=a.YLim(1) & h.YData<=a.YLim(2)))
        end
        if isempty(p.Legend)
            assert(isempty(a.Legend))
        else
            g = a.Legend;
            assert(isequal(g.String,p.Legend) && strcmp(g.Location,'northoutside'))
            assert(strcmp(g.Orientation,'horizontal') && strcmp(g.AutoUpdate,p.LegendAutoUpdate))
            assert(isequal({lines(p.LegendOrder).DisplayName},g.String))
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

function saveWindow(fig,file,n)
    for attempt = 1:3
        drawnow
        exportapp(fig,file)
        rgb = imread(file);
        [height,width,~] = size(rgb);
        % 高 DPI 下窗口可能缩在画布一角，先验标题栏两端和右栏曲线。
        edge = double(rgb(round(0.06*height),round([0.01 0.99]*width),:));
        if any(abs(edge-reshape([18 49 73],1,1,3))>=16,'all'), continue, end
        area = rgb(round(0.3*height):round(0.81*height),round(0.68*width):round(0.95*width),:);
        hasColor = any(max(area,[],3)-min(area,[],3)>110,'all');
        expectedColor = n~=4;
        if hasColor~=expectedColor, continue, end
        % 【04】只剩黑色水平线，不能把边框当作曲线。
        if n==4 && ~any(mean(max(area,[],3)<110,2)>0.85), continue, end
        if width==1920 && height==1080, return, end
        if 9*width==16*height && width>1920
            imwrite(imresize(rgb,[1080 1920]),file)
        else
            warning('原图为 %d × %d 像素，已保留原尺寸，请复核整窗。',width,height)
        end
        return
    end
    error('标题栏或曲线未完整导出，请检查 %s。',file)
end
