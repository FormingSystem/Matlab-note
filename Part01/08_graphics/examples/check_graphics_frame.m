function check_graphics_frame(folder,openLab,file,prefix,count,checkPanels)
% 检查多曲线、采样与章末教学图窗的操作、对象及整窗导出。
% SPDX-License-Identifier: Apache-2.0
    if ~isempty(folder)
        assert(~isfolder(folder) && ~isfile(folder),'请指定尚未使用的导出目录。')
        mkdir(folder)
    end
    before = findall(groot,'Type','figure');
    fig = openLab(1,'off');
    cleanup = onCleanup(@() delete(fig));
    pick = findobj(fig,'Tag','section');
    button = findobj(fig,'Tag','run');
    source = findobj(fig,'Tag','source');
    out = findobj(fig,'Tag','output');
    status = findobj(fig,'Tag','status');
    footer = findobj(fig,'Tag','check');
    prompt = footer.Text;
    assert(numel(pick.Items)==count && strcmp(button.Text,'2　运行本例'))
    for n = 1:numel(pick.Items)
        [code,response,panels] = layers_case(n,'run',file);
        pick.Value = n;
        pick.ValueChangedFcn(pick,[]);
        assert(startsWith(pick.Items{n},sprintf('【%02d】',n)))
        assert(strcmp(source.Text,code) && strcmp(status.Text,'等待运行'))
        assert(isempty(out.Text) && strcmp(footer.Text,prompt))
        assert(isempty(findall(fig,'Tag','result')) && isempty(findall(fig,'Type','axes')))
        assert(isempty(findall(fig,'Type','legend')))
        % 超过九行时，清单和回显共用十三行的显示区域。
        extra = max(0,numel(splitlines(code))-9);
        checkText(code,12)
        checkText(response,4-extra)
        assert(source.Position(4)==339+37*extra && out.Position(4)==154-37*extra)
        assert(source.FontSize==29 && out.FontSize==29)
        button.ButtonPushedFcn(button,[]);
        if ismember(n,[6 9 12 16]), button.ButtonPushedFcn(button,[]); end
        assert(strcmp(source.Text,code) && strcmp(out.Text,response))
        assert(startsWith(footer.Text,'读图') && strcmp(status.Text,'已运行'))
        targets = findall(fig,'Type','axes');
        checkDrawing(n,targets,panels,file)
        checkPanels(n,targets,panels)
        if ~isempty(folder)
            saveWindow(fig,fullfile(folder,sprintf('%s_%02d.png',prefix,n)),panels)
        end
    end
    clear cleanup
    after = findall(groot,'Type','figure');
    assert(numel(after)==numel(before) && all(isgraphics(before,'figure')))
end

function checkText(block,rows)
    lines = splitlines(block);
    assert(numel(lines)<=rows,'清单或回显超出图窗行数。')
    for j = 1:numel(lines)
        txt = lines{j};
        assert(numel(txt)+nnz(double(txt)>255)<=52,'请检查图窗行尾。')
    end
end

function checkDrawing(n,targets,panels,file)
    assert(numel(targets)==numel(panels))
    for p = panels(:).'
        a = targets([targets.UserData]==p.Tile);
        assert(isscalar(a) && isequal(a.XLim,p.XLim) && isequal(a.YLim,p.YLim))
        if isscalar(panels)
            xname = p.XLabel;
            if isempty(xname), xname = '时间 (ms)'; end
            assert(strcmp(a.XLabel.String,xname))
        end
        lines = flipud(findobj(a,'Type','line'));
        assert(numel(lines)==numel(p.Curves))
        for j = 1:numel(lines)
            h = lines(j);
            c = p.Curves(j);
            assert(h.UserData==j && strcmp(h.Tag,'sample'))
            for name = {'XData','YData','Color','LineStyle','Marker','DisplayName'}
                key = name{1};
                assert(isequaln(h.(key),c.(key)), ...
                    '清单 %02d 第 %d 格第 %d 条曲线的 %s 不符。',n,p.Tile,j,key)
            end
            % 章末第 2 例保留指定的 2 磅线宽，重合处加大叉号。
            width = 1.8;
            markerSize = 10;
            if strcmp(file,'review87.m')
                if n==2, width = 2; end
                if strcmp(c.Marker,'x'), markerSize = 18; end
            end
            assert(h.LineWidth==width && h.MarkerSize==markerSize && strcmp(h.MarkerFaceColor,'none'))
            assert(c.LineWidth==0.5 || (width==2 && c.LineWidth==2))
            assert(c.MarkerSize==6)
        end
        if isempty(p.Legend)
            assert(isempty(a.Legend))
        else
            g = a.Legend;
            assert(isequal(g.String,p.Legend) && strcmp(g.Location,'northoutside'))
            assert(strcmp(g.Orientation,'horizontal') && strcmp(g.AutoUpdate,p.LegendAutoUpdate))
            assert(isequal({lines(p.LegendOrder).DisplayName},g.String))
        end
    end
end

function saveWindow(fig,file,panels)
    curves = vertcat(panels.Curves);
    rgbLines = vertcat(curves.Color);
    expectedColor = any(max(rgbLines,[],2)-min(rgbLines,[],2)>0.5);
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
        if hasColor~=expectedColor, continue, end
        % 8.3【04】只剩黑色水平线，不能把边框当作曲线。
        if ~expectedColor && ~any(mean(max(area,[],3)<110,2)>0.85), continue, end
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
