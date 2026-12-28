function check_object_lab(folder)
% 逐项核对切换、运行与重绘。可指定尚不存在的目录导出整窗原图。
% SPDX-License-Identifier: Apache-2.0
    if nargin==0, folder = ''; end
    if ~isempty(folder)
        assert(~isfolder(folder) && ~isfile(folder),'请指定尚未使用的导出目录。')
        mkdir(folder)
    end
    before = findall(groot,'Type','figure');
    fig = object_lab(1,'off');
    cleanup = onCleanup(@() delete(fig));
    pick = findobj(fig,'Tag','section');
    button = findobj(fig,'Tag','run');
    source = findobj(fig,'Tag','source');
    out = findobj(fig,'Tag','output');
    status = findobj(fig,'Tag','status');
    footer = findobj(fig,'Tag','check');
    prompt = footer.Text;
    assert(numel(pick.Items)==10 && strcmp(button.Text,'2　运行本例'))
    for n = 1:numel(pick.Items)
        [code,response,panels] = object_case(n);
        pick.Value = n;
        pick.ValueChangedFcn(pick,[]);
        assert(startsWith(pick.Items{n},sprintf('【%02d】',n)))
        assert(strcmp(source.Text,code) && strcmp(status.Text,'等待运行'))
        assert(isempty(out.Text) && strcmp(footer.Text,prompt))
        assert(isempty(findall(fig,'Tag','result')) && isempty(findall(fig,'Type','axes')))
        checkText(code,9,52)
        checkText(response,4,52)
        button.ButtonPushedFcn(button,[]);
        % 连续运行同一双窗清单，旧图不能留在新图下面。
        if n==5, button.ButtonPushedFcn(button,[]); end
        assert(strcmp(out.Text,response) && strcmp(status.Text,'已运行'))
        assert(strcmp(source.Text,code) && startsWith(footer.Text,'读图'))
        checkPanels(fig,n,panels)
        if ~isempty(folder)
            saveWindow(fig,fullfile(folder,sprintf('g81_%02d.png',n)),panels)
        end
    end
    clear cleanup
    after = findall(groot,'Type','figure');
    assert(numel(after)==numel(before) && all(isgraphics(before,'figure')))
    fprintf('OBJECT_LAB_OK sections=10\n')
end

function checkText(block,rows,columns)
    lines = splitlines(block);
    assert(numel(lines)<=rows,'清单或回显超出图窗行数。')
    for j = 1:numel(lines)
        txt = lines{j};
        assert(numel(txt)+nnz(double(txt)>255)<=columns,'请检查图窗行尾。')
    end
end

function checkPanels(fig,n,panels)
    axesList = findall(fig,'Type','axes');
    assert(numel(axesList)==numel(panels))
    labels = findall(fig,'Tag','result','Type','uilabel');
    if n==7
        assert(isempty(panels))
        % 按屏幕上的先后次序逐格读表，防止列顺序出错而总数仍然正确。
        cells = labels(ismember({labels.Text},{'有效','失效'}));
        xy = vertcat(cells.Position);
        [~,order] = sortrows(xy,[-2 1]);
        valid = reshape(strcmp({cells(order).Text},'有效'),3,3).';
        assert(isequal(valid,logical([1 1 1; 1 1 0; 0 0 0])))
        return
    end
    names = {'f  /  ax','f2  /  ax2'};
    for j = 1:numel(panels)
        a = axesList(arrayfun(@(ax) ax.UserData==j,axesList));
        info = panels(j);
        curves = findall(a,'Type','line');
        assert(isscalar(a))
        if isempty(info.x)
            assert(isempty(curves))
            caption = '空坐标轴';
        else
            assert(isscalar(curves))
            assert(isequal(curves.XData(:),info.x) && isequal(curves.YData(:),info.y))
            assert(strcmp(a.XLabel.String,'时间 (ms)'))
            if n==10
                assert(strcmp(a.YLabel.String,'电压 (V)'))
            else
                assert(strcmp(a.YLabel.String,'电流 (mA)'))
            end
            caption = sprintf('重绘　原线宽 %g 磅',info.width);
        end
        assert(any(strcmp({labels.Text},[names{j} '　' caption])))
    end
end

function saveWindow(fig,file,panels)
    for attempt = 1:3
        drawnow
        exportapp(fig,file)
        rgb = double(imread(file));
        [h,w,~] = size(rgb);
        edge = rgb(round(0.06*h),round([0.01 0.99]*w),:);
        if any(abs(edge-reshape([18 49 73],1,1,3))>=16,'all'), continue, end
        % 轴的对象存在时仍可能被不透明控件遮住。另查每个绘图区。
        ok = true;
        for j = 1:numel(panels)
            if isscalar(panels)
                rows = [0.30 0.78];
            elseif j==1
                rows = [0.30 0.45];
            else
                rows = [0.62 0.77];
            end
            area = rgb(round(rows(1)*h):round(rows(2)*h),round(0.68*w):round(0.96*w),:);
            ink = area(:,:,1)<100 & area(:,:,2)<130 & area(:,:,3)<170;
            blue = area(:,:,1)<35 & area(:,:,3)>110;
            ok = ok && any(ink,'all') && (any(blue,'all')==~isempty(panels(j).x));
        end
        if ok, return, end
    end
    error('图窗标题或坐标轴未正确导出，请检查 %s。',file)
end
