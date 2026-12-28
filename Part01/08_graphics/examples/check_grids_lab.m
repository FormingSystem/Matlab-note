function check_grids_lab(folder)
% 检查 8.5 教学图窗。给出尚未使用的目录时，导出 18 张整窗图。
% SPDX-License-Identifier: Apache-2.0
    if nargin<1, folder = ''; end
    if ~isempty(folder)
        assert(~isfolder(folder) && ~isfile(folder),'请用一个新的导出目录。')
        mkdir(folder)
    end
    before = findall(groot,'Type','figure');
    fig = grids_lab(1,'off');
    cleanup = onCleanup(@() delete(fig));
    pick = findobj(fig,'Tag','section');
    button = findobj(fig,'Tag','run');
    source = findobj(fig,'Tag','source');
    out = findobj(fig,'Tag','output');
    status = findobj(fig,'Tag','status');
    footer = findobj(fig,'Tag','check');
    prompt = footer.Text;
    assert(numel(pick.Items)==18 && strcmp(button.Text,'2　运行本例'))
    assert(isscalar(findobj(fig,'Text','4　核对坐标与读数')))
    for n=1:18
        [code,response,p] = grids_case(n);
        pick.Value = n;
        pick.ValueChangedFcn(pick,[]);
        assert(startsWith(pick.Items{n},sprintf('【%02d】',n)))
        assert(strcmp(source.Text,code) && strcmp(status.Text,'等待运行'))
        assert(isempty(out.Text) && strcmp(footer.Text,prompt))
        assert(isempty(findall(fig,'Tag','result')) && isempty(findall(fig,'Type','axes')))
        checkText(code,9)
        checkText(response,4)
        button.ButtonPushedFcn(button,[]);
        if ismember(n,[4 6 10 13 15]), button.ButtonPushedFcn(button,[]); end
        assert(strcmp(source.Text,code) && strcmp(out.Text,response))
        assert(startsWith(footer.Text,'读图') && strcmp(status.Text,'已运行'))
        if strcmp(p.Type,'table')
            checkTable(fig,n,p)
        else
            a = findall(fig,'Type','axes');
            assert(isscalar(a) && isequal(a.XLim,p.XLim) && isequal(a.YLim,p.YLim))
            checkAxes(a,n,p)
        end
        if ~isempty(folder)
            saveWindow(fig,fullfile(folder,sprintf('g85_%02d.png',n)),n)
        end
    end
    clear cleanup
    after = findall(groot,'Type','figure');
    assert(numel(after)==numel(before) && all(isgraphics(before,'figure')))
    fprintf('GRIDS_LAB_OK sections=18\n')
end

function checkText(block,rows)
    lines = splitlines(block);
    assert(numel(lines)<=rows,'清单或回显超出图窗行数。')
    for j = 1:numel(lines)
        txt = lines{j};
        assert(numel(txt)+nnz(double(txt)>255)<=52,'请检查图窗行尾。')
    end
end

function checkTable(fig,n,p)
    assert(isempty(findall(fig,'Type','axes')))
    [m,k] = size(p.XData);
    for i = 1:m
        for j = 1:k
            tag = findobj(fig,'Tag','result','UserData',[i j]);
            assert(isscalar(tag))
            values = sscanf(tag.Text,'(%g, %g) %g');
            expected = [p.XData(i,j); p.YData(i,j)];
            if ~isempty(p.ZData), expected(3,1) = p.ZData(i,j); end
            assert(isequal(values,expected))
            highlight = isequal(tag.BackgroundColor,[0 105 97]/255);
            if n==4
                assert(highlight==(i==j))
            else
                assert(highlight==((i==2 && j==3) || (n==3 && i==3 && j==2)))
            end
        end
    end
end

function checkAxes(a,n,p)
    h = findobj(a,'Type',p.Type);
    assert(isscalar(h))
    assert(isequal(h.XData,p.XData) && isequal(h.YData,p.YData) && isequal(h.ZData,p.ZData))
    if ismember(n,[9 16])
        labels = {'列号','行号'};
    elseif n==14
        labels = {'横向位置 (mm)','纵向位置 (mm)'};
    elseif n==18
        labels = {'电压 (V)','电容 (mF)'};
    else
        labels = {'电压 (V)','电阻 (Ω)'};
    end
    assert(isequal({a.XLabel.String,a.YLabel.String},labels))
    point = findobj(a,'Tag','guide');
    if strcmp(p.Type,'surface')
        assert(isequal(a.ZLim,p.ZLim) && strcmp(a.ZLabel.String,'功率 (W)'))
        assert(isequal(h.FaceColor,p.FaceColor) && isequal(h.EdgeColor,p.EdgeColor))
        assert(isequal(h.CData,p.CData) && isscalar(point))
        expected = [6 8 4.5];
        if n==9, expected = [3 2 4.5]; end
        assert(isequal([point.XData point.YData point.ZData],expected))
    else
        assert(isequal(h.LevelList,p.LevelList))
        assert(isequal(h.ContourMatrix,p.ContourMatrix) && isempty(h.ContourMatrix)==(n==15))
        if n==13
            assert(isscalar(point) && point.YData==8 && abs(point.XData-5.6)<1e-12)
        else
            assert(isempty(point))
        end
    end
end

function saveWindow(fig,file,n)
    for attempt=1:3
        drawnow
        exportapp(fig,file)
        rgb = imread(file);
        [height,width,~] = size(rgb);
        edge = double(rgb(round(0.06*height),round([0.01 0.99]*width),:));
        if any(abs(edge-reshape([18 49 73],1,1,3))>=16,'all'), continue, end
        area = rgb(round(0.34*height):round(0.79*height),round(0.67*width):round(0.94*width),:);
        % 表格有深绿强调格；图形中只有【15】的指定高度没有交线。
        hasColor = any(max(area,[],3)-min(area,[],3)>90,'all');
        if hasColor~=(n~=15), continue, end
        % 按深度排序时，曲面可能挡住同一坐标上的半个红点。
        % 本节固定 15 磅标记，检查其红色中心在整窗内的面积比例。
        if ismember(n,[6:9 17])
            red = area(:,:,1)>150 & area(:,:,2)<90 & area(:,:,3)<90;
            assert(nnz(red)>1e-4*height*width,'第 %d 例红点被遮挡。',n)
        end
        if width==1920 && height==1080, return, end
        assert(9*width==16*height && width>1920,'请核对原图尺寸和系统缩放。')
        imwrite(imresize(rgb,[1080 1920]),file)
        return
    end
    error('第 %d 例图窗内容未完整导出。',n)
end
