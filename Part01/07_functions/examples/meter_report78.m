function fig = meter_report78(folder)
% meter_report78() 回放实测日志。传入不存在的目录，导出 meter_archive78.png。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    raw = fileread(fullfile(here,'..','assets','meter_archive78.txt'),'Encoding','UTF-8');
    rows = splitlines(strip(raw));
    pattern = '(source|copy|extract)  both local, note=(\d), app_main\((\d+)\)=(\d+)';
    runs = regexp(raw,pattern,'tokens');
    assert(numel(rows)==11 && numel(runs)==3,'请核对实验日志。')
    scale = 1;
    if nargin == 0
        screen = get(groot,'ScreenSize');
        scale = min([1,(screen(3)-64)/1920,(screen(4)-130)/1080]);
    else
        assert(~isfolder(folder) && ~isfile(folder),'请指定尚不存在的导出目录。')
        [ok,msg] = mkdir(folder);
        assert(ok && isempty(msg),'无法创建新的导出目录。')
    end
    box = @(r) round(scale*r);
    navy = '#123149'; teal = '#006961'; white = '#FFFFFF';
    gray = '#ECF2F6'; ink = '#435D72'; amber = '#9D3B05';
    pale = '#E1F4F0'; cream = '#FFF0DF';
    fig = uifigure('Name','工程复制与归档导入','Visible','off','Resize','off', ...
        'Position',box([24 48 1920 1080]),'Color',gray);
    label([0 956 1920 124],'',1,navy,navy);
    label([42 970 1300 96],'复制工程目录与导入工程归档',48,white,navy);
    label([1586 979 305 78],'实测日志回放',33,white,navy);
    label([30 100 1150 826],'',1,white,white);
    label([60 838 1090 78],'实测回显　meter_archive78.txt',34,teal,white);
    for j = 1:numel(rows)
        bg = white;
        if ismember(j,[4 7 11]), bg = pale; end
        if j==9, bg = cream; end
        line = label([54 778-64*(j-1) 1102 59],[' ' rows{j}],34,navy,bg);
        line.FontName = 'Consolas';
        line.FontWeight = 'normal';
        line.Tag = sprintf('log%d',j);
    end

    label([1206 441 684 485],'',1,white,white);
    label([1234 838 630 78],'同一个函数，三次调用',36,teal,white);
    col = [1233 1451 1569 1721];
    widths = [206 108 140 145];
    names = {'打开方式','输入','返回值','note.txt'};
    modes = {'原工程','目录副本','归档导入'};
    identifiers = {'source','copy','extract'};
    present = {'无','有'};
    for j = 1:4
        heading = label([col(j) 756 widths(j) 74],names{j},30,ink,white);
        if j>1, heading.HorizontalAlignment = 'center'; end
    end
    for j = 1:3
        y = 748-92*j;
        fields = runs{j};
        assert(strcmp(fields{1},identifiers{j}),'请检查日志行的顺序。')
        hasNote = str2double(fields{2});
        bg = pale; fg = teal;
        if ~hasNote, bg = cream; fg = amber; end
        label([col(1) y widths(1) 78],modes{j},34,navy,white);
        inputValue = label([col(2) y widths(2) 78],fields{3},37,navy,white);
        inputValue.HorizontalAlignment = 'center';
        n = label([col(3) y widths(3) 78],fields{4},43,teal,pale);
        n.HorizontalAlignment = 'center';
        mark = label([col(4) y widths(4) 78],present{1+hasNote},36,fg,bg);
        mark.HorizontalAlignment = 'center';
    end

    label([1206 100 684 318],'',1,white,white);
    label([1234 326 636 74],'为什么少了一份文件？',34,amber,white);
    note = label([1234 124 632 192], ...
        ['note.txt 没有加入工程。复制整个目录时，副本中仍有这份笔记。' ...
         '导出 Meter.mlproj 时没有收录它，因此解包后找不到它。'],30,navy,white);
    note.WordWrap = 'on';
    note.FontWeight = 'normal';
    note.VerticalAlignment = 'top';
    label([38 14 1850 68], ...
        '只读回放　窗口仅读取已保存的日志。both local 表示入口和辅助函数都来自本次打开的目录。',30,navy,gray);
    if nargin == 0
        fig.Visible = 'on';
    else
        saveWindow(fig,fullfile(folder,'meter_archive78.png'))
        fig = [];
    end

    function h = label(rect,text,size,fg,bg)
        h = uilabel(fig,'Position',box(rect),'Text',text,'FontName','Microsoft YaHei UI', ...
            'FontColor',fg,'BackgroundColor',bg,'Interpreter','none', ...
            'FontSize',max(1,size*scale),'FontWeight','bold');
    end
end

function saveWindow(fig,file)
    cleanup = onCleanup(@() delete(fig));
    for attempt = 1:3
        drawnow
        exportapp(fig,file)
        rgb = imread(file);
        [h,w,~] = size(rgb);
        assert(w>=1920 && h>=1080 && abs(9*w-16*h)<=9,'请检查屏幕缩放比例。')
        edge = double(rgb(round(.06*h),round([.01 .99]*w),:));
        if any(abs(edge-reshape([18 49 73],1,1,3))>=16,'all'), continue, end
        % 分数缩放时仅复制外沿补足 16:9，再将完整窗口等比缩小。
        if w~=1920 || h~=1080
            n = ceil(max(w/16,h/9));
            x = (1:16*n)-floor((16*n-w)/2);
            y = (1:9*n)-floor((9*n-h)/2);
            rgb = rgb(max(1,min(h,y)),max(1,min(w,x)),:);
            imwrite(imresize(rgb,[1080 1920]),file)
        end
        return
    end
    error('标题栏未完整导出。')
end
