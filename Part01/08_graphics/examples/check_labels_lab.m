function check_labels_lab(folder)
% 运行 8.6 图窗的选择和执行回调。指定新目录时，导出 23 张完整结果图。
% SPDX-License-Identifier: Apache-2.0
    if nargin<1, folder = ''; end
    if ~isempty(folder)
        assert(~isfolder(folder) && ~isfile(folder),'请指定尚未使用的导出目录。')
        mkdir(folder)
    end
    before = findall(groot,'Type','figure');
    fig = labels_lab(1,'off');
    cleanup = onCleanup(@() delete(fig));
    pick = findobj(fig,'Tag','section');
    button = findobj(fig,'Tag','run');
    source = findobj(fig,'Tag','source');
    out = findobj(fig,'Tag','output');
    status = findobj(fig,'Tag','status');
    footer = findobj(fig,'Tag','check');
    prompt = footer.Text;
    assert(numel(pick.Items)==23 && strcmp(button.Text,'2　运行本例'))
    assert(isscalar(findobj(fig,'Text','4　核对标注与文件')))
    for n = 1:23
        [code,response,p] = labels_case(n);
        pick.Value = n;
        pick.ValueChangedFcn(pick,[]);
        assert(startsWith(pick.Items{n},sprintf('【%02d】',n)))
        assert(strcmp(source.Text,code) && strcmp(status.Text,'等待运行'))
        assert(isempty(out.Text) && strcmp(footer.Text,prompt))
        assert(isempty(findall(fig,'Tag','result')) && isempty(findall(fig,'Type','axes')))
        assert(isempty(findall(fig,'Type','uiimage')))
        rows = max(9,numel(splitlines(code)));
        assert(rows<=12 && numel(splitlines(response))<=13-rows)
        assert(source.Position(4)==339+37*(rows-9) && out.Position(4)==154-37*(rows-9))
        assert(source.FontSize==29 && out.FontSize==29)
        lines = splitlines([code newline response]);
        for k = 1:numel(lines)
            txt = lines{k};
            assert(numel(txt)+nnz(double(txt)>255)<=52,'请检查第 %d 例图窗行尾。',n)
        end
        button.ButtonPushedFcn(button,[]);
        if ismember(n,[3 7 15 18 23]), button.ButtonPushedFcn(button,[]); end
        assert(strcmp(source.Text,code) && strcmp(out.Text,response))
        assert(startsWith(footer.Text,'读图') && strcmp(status.Text,'已运行'))
        axesList = findall(fig,'Type','axes');
        preview = findall(fig,'Type','uiimage');
        if ~isempty(p.Pixels)
            assert(isempty(axesList) && isscalar(preview) && strcmp(preview.ScaleMethod,'fit'))
            assert(isequal(preview.ImageSource,p.Pixels),'第 %d 例未使用实际文件的像素。',n)
            caption = sprintf('文件实图　%d × %d 像素',size(p.Pixels,2),size(p.Pixels,1));
            assert(isscalar(findobj(fig,'Text',caption)))
        else
            expected = p.Axes;
            if n==18, expected = p.NewAxes; end
            assert(isempty(preview) && numel(axesList)==numel(expected))
            for j = 1:numel(expected)
                a = axesList([axesList.UserData]==j);
                checkAxes(a,expected(j),n)
            end
        end
        if ~isempty(folder)
            saveWindow(fig,fullfile(folder,sprintf('g86_%02d.png',n)),n)
        end
    end
    clear cleanup
    after = findall(groot,'Type','figure');
    assert(numel(after)==numel(before) && all(isgraphics(before,'figure')))
    fprintf('LABELS_LAB_OK sections=23\n')
end

function checkAxes(a,t,n)
    assert(isscalar(a) && isequal(a.XLim,t.XLim) && isequal(a.YLim,t.YLim))
    assert(isequal({a.XLabel.String,a.YLabel.String,a.Title.String},{t.XLabel,t.YLabel,t.Title}))
    if n==23
        assert(isequal(a.XTick,0:4))
        assert(isequal(a.YTick,2:max(t.Lines.YData)))
        assert(isequal(str2double(a.XTickLabel(:)),a.XTick(:)))
        assert(isequal(str2double(a.YTickLabel(:)),a.YTick(:)))
    else
        assert(isequal(a.XTick,t.XTick) && isequal(a.YTick,t.YTick))
        assert(isequal(a.XTickLabel(:),t.XTickLabel(:)) && isequal(a.YTickLabel(:),t.YTickLabel(:)))
    end
    if n==1
        c = findobj(a,'Type','contour');
        assert(isscalar(c) && isequal(c.LevelList,6) && isequal(c.ContourMatrix,t.Contour.ContourMatrix))
        return
    end
    h = findobj(a,'Type','line');
    assert(isscalar(h) && isequal(h.XData,t.Lines.XData) && isequal(h.YData,t.Lines.YData))
    assert(isequal(h.Color,t.Lines.Color) && strcmp(h.Marker,t.Lines.Marker))
    assert(strcmp(a.TickDir,'out'))
    assert(strcmp(h.Tag,t.Lines.Tag) && strcmp(h.LineStyle,t.Lines.LineStyle))
    txt = findobj(a,'Type','text');
    assert(numel(txt)==numel(t.Text))
    if ~isempty(txt)
        assert(isequal(txt.Position,t.Text.Position) && strcmp(txt.String,t.Text.String))
        assert(strcmp(txt.HorizontalAlignment,t.Text.HorizontalAlignment))
        assert(strcmp(txt.VerticalAlignment,t.Text.VerticalAlignment))
    end
    checkReference(findobj(a,'Type','constantline','InterceptAxis','x'),t.XLines)
    checkReference(findobj(a,'Type','constantline','InterceptAxis','y'),t.YLines)
end

function checkReference(h,ref)
    assert(numel(h)==numel(ref))
    if ~isempty(h)
        assert(h.Value==ref.Value && strcmp(h.Label,ref.Label))
        assert(strcmp(h.LineStyle,ref.LineStyle) && isequal(h.Color,ref.Color))
        assert(strcmp(h.LabelOrientation,ref.LabelOrientation))
    end
end

function saveWindow(fig,file,n)
    for attempt = 1:3
        drawnow
        exportapp(fig,file)
        rgb = imread(file);
        [height,width,~] = size(rgb);
        edge = double(rgb(round(0.06*height),round([0.01 0.99]*width),:));
        if any(abs(edge-reshape([18 49 73],1,1,3))>=16,'all'), continue, end
        area = double(rgb(round(0.34*height):round(0.75*height),round(0.61*width):round(0.98*width),:));
        % 验证预览框内蓝、红两条曲线的位置，避免只读到控件而未画出图片。
        [yb,xb] = find(area(:,:,3)-area(:,:,1)>90);
        [yr,xr] = find(area(:,:,1)-area(:,:,3)>90);
        hasBlue = ~isempty(xb);
        hasRed = ~isempty(xr);
        if hasBlue~=ismember(n,[1:13 15:20 22 23]), continue, end
        if hasRed~=ismember(n,[7:10 14 15 19 21:23]), continue, end
        if n==15 && max(yb)>=min(yr), continue, end
        if ismember(n,[22 23]) && max(xb)>=min(xr), continue, end
        if width==1920 && height==1080, return, end
        assert(9*width==16*height && width>1920,'请核对图窗原图尺寸和系统缩放。')
        imwrite(imresize(rgb,[1080 1920]),file)
        return
    end
    error('第 %d 例整窗导出缺少标题栏、曲线或正确的分图。',n)
end
