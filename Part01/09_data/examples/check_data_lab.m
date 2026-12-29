function check_data_lab(readCases,openLab,prefix,folder)
% 同一节先独跑所有清单，再用读者的入口切换、重跑并按需导出。
% SPDX-License-Identifier: Apache-2.0
    if ~isempty(folder)
        assert(~isfolder(folder) && ~isfile(folder),'请指定尚未使用的导出目录。')
        mkdir(folder)
    end
    original = pwd;
    before = findall(groot,'Type','figure');
    [blocks,outputs] = readCases();
    assert(strcmp(pwd,original),'清单复算后没有恢复原目录。')
    fig = openLab(1,'off');
    cleanup = onCleanup(@() delete(fig));
    pick = findobj(fig,'Tag','section');
    button = findobj(fig,'Tag','run');
    source = findobj(fig,'Tag','source');
    out = findobj(fig,'Tag','output');
    status = findobj(fig,'Tag','status');
    note = findobj(fig,'Tag','check');
    prompt = note.Text;
    assert(isequal(pick.Items(:),{blocks.label}.') && pick.Value==1)
    assert(strcmp(button.Text,'2　运行本例') && source.FontSize==30 && out.FontSize==30)
    assert(isempty(out.Text) && strcmp(source.Text,blocks(1).code))
    for k = 1:numel(blocks)
        item = blocks(k);
        pick.Value = k;
        pick.ValueChangedFcn(pick,[]);
        assert(startsWith(pick.Items{k},sprintf('【%02d】',k)))
        assert(strcmp(source.Text,item.code) && strcmp(status.Text,'等待运行'))
        assert(isempty(out.Text) && strcmp(note.Text,prompt))
        checkText(item.label,'源码',source.Text,15,52)
        checkText(item.label,'回显',outputs{k},7,32)
        assert(~isempty(item.note) && strlength(item.note)<=64,'%s 请核对读图说明长度。',item.label)
        % 连续运行同一节，不能沿用上一次的文件状态、旧字段或回显。
        for run = 1:2
            button.ButtonPushedFcn(button,[]);
            assert(strcmp(pwd,original),'%s 运行后没有恢复原目录。',item.label)
            assert(strcmp(status.Text,'已运行') && strcmp(note.Text,item.note))
            assert(strcmp(source.Text,item.code) && strcmp(out.Text,outputs{k}), ...
                '%s 第 %d 次执行的清单或回显不符。',item.label,run)
        end
        if ~isempty(folder)
            saveWindow(fig,fullfile(folder,sprintf('%s_%02d.png',prefix,k)))
        end
    end
    clear cleanup
    after = findall(groot,'Type','figure');
    assert(numel(after)==numel(before) && all(isgraphics(before,'figure')))
    fprintf('%s_OK sections=%d\n',upper(func2str(openLab)),numel(blocks))
end

function checkText(name,kind,body,height,width)
    lines = splitlines(body);
    assert(numel(lines)<=height,'%s 的%s超过 %d 行。',name,kind,height)
    for k = 1:numel(lines)
        line = lines{k};
        assert(numel(line)+nnz(double(line)>255)<=width, ...
            '%s 的%s第 %d 行超过 %d 个半角字符。',name,kind,k,width)
    end
end

function saveWindow(fig,file)
    for attempt = 1:3
        drawnow
        exportapp(fig,file)
        rgb = imread(file);
        [h,w,~] = size(rgb);
        % 高 DPI 下先查标题条两端、橙色按钮和三个正文区，避免保存缩在角落的图窗。
        edge = double(rgb(round(0.06*h),round([0.01 0.99]*w),:));
        if any(abs(edge-reshape([18 49 73],1,1,3))>=16,'all'), continue, end
        button = double(rgb(round(0.06*h),round(0.8*w),:));
        if any(abs(button-reshape([183 71 9],1,1,3))>=22,'all'), continue, end
        ink = max(rgb,[],3)<145;
        if ~any(ink(round(0.26*h):round(0.91*h),round(0.03*w):round(0.59*w)),'all') || ...
           ~any(ink(round(0.26*h):round(0.59*h),round(0.63*w):round(0.97*w)),'all') || ...
           ~any(ink(round(0.75*h):round(0.95*h),round(0.63*w):round(0.97*w)),'all')
            continue
        end
        frame = fitFrame(rgb);
        if w~=1920 || h~=1080
            imwrite(frame,file)
        end
        return
    end
    error('标题栏、按钮或内容导出不完整，请检查 %s。',file)
end

function frame = fitFrame(rgb)
    [h,w,~] = size(rgb);
    % exportapp 在分数缩放下分别取整两条边。按高度折算的宽度最多偏差一像素。
    assert(w>=1920 && h>=1080 && abs(9*w-16*h)<=9, ...
        '原图为 %d × %d，请先检查屏幕缩放比例。',w,h)
    if 9*w~=16*h
        % 复制最外一行或一列，居中补至能容纳整张图的最小 16:9 画布。
        n = ceil(max(w/16,h/9));
        x = (1:16*n)-floor((16*n-w)/2);
        y = (1:9*n)-floor((9*n-h)/2);
        rgb = rgb(max(1,min(h,y)),max(1,min(w,x)),:);
    end
    if w>1920 || h>1080
        frame = imresize(rgb,[1080 1920]);
    else
        frame = rgb;
    end
end
