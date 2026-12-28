function check_plot_lab(folder)
% 核对 8.2 的清单、回显、坐标、曲线样式和辅助标注。传新目录可导出整窗。
% SPDX-License-Identifier: Apache-2.0
    if nargin==0, folder = ''; end
    if ~isempty(folder)
        assert(~isfolder(folder) && ~isfile(folder),'请指定尚未使用的导出目录。')
        mkdir(folder)
    end
    before = findall(groot,'Type','figure');
    fig = plot_lab(1,'off');
    cleanup = onCleanup(@() delete(fig));
    pick = findobj(fig,'Tag','section');
    button = findobj(fig,'Tag','run');
    source = findobj(fig,'Tag','source');
    out = findobj(fig,'Tag','output');
    status = findobj(fig,'Tag','status');
    footer = findobj(fig,'Tag','check');
    prompt = footer.Text;
    assert(numel(pick.Items)==20 && strcmp(button.Text,'2　运行本例'))
    for n = 1:numel(pick.Items)
        [code,response,curves] = plot_case(n);
        pick.Value = n;
        pick.ValueChangedFcn(pick,[]);
        assert(startsWith(pick.Items{n},sprintf('【%02d】',n)))
        assert(strcmp(source.Text,code) && strcmp(status.Text,'等待运行'))
        assert(isempty(out.Text) && strcmp(footer.Text,prompt))
        assert(isempty(findall(fig,'Tag','result')) && isempty(findall(fig,'Type','axes')))
        checkText(code,9)
        checkText(response,4)
        button.ButtonPushedFcn(button,[]);
        if ismember(n,[3 19]), button.ButtonPushedFcn(button,[]); end
        assert(strcmp(source.Text,code) && strcmp(out.Text,response))
        assert(startsWith(footer.Text,'读图'))
        if n==3
            assert(isempty(curves) && isempty(findall(fig,'Type','axes')))
            assert(strcmp(response,'MATLAB:samelen') && strcmp(status.Text,'已捕获错误'))
        else
            assert(strcmp(status.Text,'已运行'))
            checkAxes(fig,n,curves)
        end
        if ~isempty(folder)
            saveWindow(fig,fullfile(folder,sprintf('g82_%02d.png',n)),n)
        end
    end
    clear cleanup
    after = findall(groot,'Type','figure');
    assert(numel(after)==numel(before) && all(isgraphics(before,'figure')))
    fprintf('PLOT_LAB_OK sections=20\n')
end

function checkText(block,rows)
    lines = splitlines(block);
    assert(numel(lines)<=rows,'清单或回显超出图窗行数。')
    for j = 1:numel(lines)
        txt = lines{j};
        assert(numel(txt)+nnz(double(txt)>255)<=52,'请检查图窗行尾。')
    end
end

function checkAxes(fig,n,curves)
    a = findall(fig,'Type','axes');
    assert(isscalar(a))
    lines = findall(a,'Tag','sample');
    assert(numel(lines)==numel(curves))
    for j = 1:numel(curves)
        h = lines([lines.UserData]==j);
        assert(isscalar(h))
        for key = {'XData','YData','LineStyle','Marker','Color'}
            assert(isequal(h.(key{1}),curves(j).(key{1})), ...
                '清单 %02d 第 %d 条线的 %s 不符。',n,j,key{1})
        end
        assert(strcmp(h.MarkerFaceColor,'none'))
        if n<=15 || n==20
            % 先验清单的真实属性，再验教学图窗的缩印尺寸。none 仍须保持为空。
            assert(curves(j).LineWidth==0.5 && curves(j).MarkerSize==6)
            assert(h.LineWidth==1.8 && h.MarkerSize==10)
        else
            assert(h.LineWidth==curves(j).LineWidth && h.MarkerSize==curves(j).MarkerSize)
        end
        assert(all(h.XData>=a.XLim(1) & h.XData<=a.XLim(2)))
        assert(all(h.YData>=a.YLim(1) & h.YData<=a.YLim(2)))
    end
    if n==19
        checkSquare(a,curves)
        return
    end
    assert(numel(findall(a,'Type','line'))==numel(lines))
    if numel(lines)>1
        labels = findall(a,'Tag','number');
        assert(numel(labels)==numel(lines))
        for j = 1:numel(lines)
            assert(strcmp(labels([labels.UserData]==j).String,sprintf('h(%d)',j)))
        end
    end
    x = '时间 (ms)';
    y = '电压 (V)';
    switch n
        case {1,4}
            x = '样本序号';
        case 5
            x = '通道序号';
        case 9
            x = '电压 (V)';
            y = '时间 (ms)';
        case 20
            y = '电流 (mA)';
    end
    assert(strcmp(a.XLabel.String,x) && strcmp(a.YLabel.String,y))
end

function checkSquare(a,curves)
    assert(strcmp(a.XAxisLocation,'origin') && strcmp(a.YAxisLocation,'origin'))
    assert(~any(a.XTick==0) && ~any(a.YTick==0))
    labels = findall(a,'Tag','annotation');
    assert(nnz(strcmp({labels.String},'0'))==1)
    assert(all(ismember({'x','y','h(1)   0.5','h(2)   0.25'},{labels.String})))
    guides = findall(a,'Tag','guide');
    assert(numel(guides)==3 && all(ismember({'>','^'},{guides.Marker})))
    assert(guides(strcmp({guides.Marker},'>')).XData==a.XLim(2))
    assert(guides(strcmp({guides.Marker},'^')).YData==a.YLim(2))
    gap = guides(strcmp({guides.LineStyle},':'));
    assert(isequal(gap.XData,[0.5 0.5]) && isequal(gap.YData,[0.25 0.5]))
    assert(strcmp(gap.Marker,'none') && ~any(curves(1).XData==0.5))
    assert(curves(2).YData(curves(2).XData==0.5)==0.25)
end

function saveWindow(fig,file,n)
    for attempt = 1:3
        drawnow
        exportapp(fig,file)
        rgb = imread(file);
        [h,w,~] = size(rgb);
        edge = double(rgb(round(0.06*h),round([0.01 0.99]*w),:));
        if any(abs(edge-reshape([18 49 73],1,1,3))>=16,'all'), continue, end
        % 深色标题或轴线不能替代彩色曲线。报错和单点无标记两例应无彩线。
        area = rgb(round(0.32*h):round(0.79*h),round(0.68*w):round(0.96*w),:);
        ink = any(max(area,[],3)<145,'all');
        color = any(max(area,[],3)-min(area,[],3)>80,'all');
        if ink && color==~ismember(n,[3 14]), return, end
    end
    error('标题栏或绘图区未按预期导出，请检查 %s。',file)
end
