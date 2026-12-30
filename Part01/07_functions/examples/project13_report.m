function fig = project13_report(folder)
% project13_report() 阅读工程实验日志。传入一个不存在的目录，导出三张完整图窗。
% SPDX-License-Identifier: Apache-2.0
    files = {'project_scope_test.txt','project_refs.txt','project_shadow.txt'};
    data = fullfile(fileparts(mfilename('fullpath')),'..','assets');
    tabs = {'1　脚本与工作区','2　工程引用','3　同名函数'};
    notes = {
        '找到脚本', 'plain.open 行的 which 和 path 都是 1。已能按名找到脚本，n?、y? 仍为 0。这里的 NaN 只是缺值占位。'
        '手动运行', 'plain.run 行出现 n = 4 和 y = 8。关闭工程后，脚本目录退出搜索路径，这两个值仍留在基础工作区。'
        '重新打开', '把旧值设为 5 和 10。普通工程重开后保留旧值。指定启动脚本后，重开工程会执行脚本，把旧值改为 4 和 8。'
        '先查两个函数', 'App 和 Sensor 列记录能否找到对应函数。只加工程引用，漏配 Sensor 的 lib 路径，调用仍在第 2 行报错。'
        '再查接收变量', '补上路径后，输入 400 得 0.8 V，输入 125 得 0.25 V。短横线表示没有 z13。locals 为 0，函数局部变量未进入基础工作区。'
        '打开时运行了哪些脚本', '最后两列记录启动标记是否存在。只配置 Sensor 时，打开 App 就出现第一个标记。两个工程都配置后，两个标记都出现。'
        '先看当前文件夹', '当前文件夹是 App。两个工程各有一个 read_count.m。第一轮先找到 App 中的函数，调用得到 20。'
        '只移走一个文件', '用 movefile 把 App 中的同名文件移到两个工程之外。当前文件夹和工程引用都保持不变。'
        '立即再次调用', '这次没有先清除函数或刷新路径，再次调用就得到 10。随后用 which 核对，只剩下 Sensor 库中的函数。'
    };
    scale = 1;
    if nargin == 0
        screen = get(groot,'ScreenSize');
        scale = min([1,(screen(3)-64)/1920,(screen(4)-130)/1080]);
    else
        assert(~isfolder(folder) && ~isfile(folder),'导出目录必须尚不存在。')
        mkdir(folder)
    end
    box = @(r) round(scale*r);
    navy = '#123149'; teal = '#006961'; white = '#FFFFFF';
    font = 'Microsoft YaHei UI';
    fig = uifigure('Name','工程与工作区','Visible','off','Resize','off', ...
        'Position',box([24 48 1920 1080]),'Color','#ECF2F6');
    label([0 956 1920 124],'',1,navy,navy);
    label([36 976 370 84],'工程与工作区',44,white,navy);
    label([437 983 165 70],'选择记录',31,white,navy);
    buttons = gobjects(1,3);
    for k = 1:3
        buttons(k) = uibutton(fig,'Text',tabs{k},'FontName',font,'FontSize',32*scale, ...
            'FontWeight','bold','Position',box([610+430*(k-1) 980 410 76]), ...
            'ButtonPushedFcn',@(~,~) select(k),'Tag',sprintf('record%d',k));
    end
    label([30 100 1230 826],'',1,white,white);
    title = label([56 846 1180 67],'',34,teal,white);
    log = label([56 118 1184 716],'',30,navy,white);
    log.FontName = 'Consolas';
    log.FontWeight = 'normal';
    log.VerticalAlignment = 'top';
    log.Tag = 'log';
    heads = gobjects(1,3);
    texts = gobjects(1,3);
    for k = 1:3
        y = 664-282*(k-1);
        label([1282 y 608 262],'',1,white,white);
        heads(k) = label([1308 y+189 558 60],'',34,teal,white);
        texts(k) = label([1308 y+10 558 178],'',29,navy,white);
        texts(k).WordWrap = 'on';
        texts(k).FontWeight = 'normal';
        texts(k).VerticalAlignment = 'top';
    end
    label([36 16 1850 64],'只读回放　切换记录只读取已保存的实测日志，不会打开工程或运行示例。',30,navy,'#ECF2F6');
    if nargin == 0
        select(1)
        fig.Visible = 'on';
    else
        exportAll(fig,buttons,folder)
        fig = [];
    end

    function h = label(rect,text,size,fg,bg)
        h = uilabel(fig,'Position',box(rect),'Text',text,'FontName',font, ...
            'FontColor',fg,'BackgroundColor',bg,'Interpreter','none', ...
            'FontSize',max(1,size*scale),'FontWeight','bold');
    end

    function select(index)
        body = strip(fileread(fullfile(data,files{index})));
        title.Text = ['实测日志　' files{index}];
        log.Text = body;
        sizes = [37 30 40];
        log.FontSize = sizes(index)*scale;
        for j = 1:3
            buttons(j).BackgroundColor = white;
            buttons(j).FontColor = navy;
            heads(j).Text = notes{3*(index-1)+j,1};
            texts(j).Text = notes{3*(index-1)+j,2};
        end
        buttons(index).BackgroundColor = '#B74709';
        buttons(index).FontColor = white;
    end
end

function exportAll(fig,buttons,folder)
    cleanup = onCleanup(@() delete(fig));
    for k = 1:3
        buttons(k).ButtonPushedFcn(buttons(k),[]);
        saveWindow(fig,fullfile(folder,sprintf('project13_%02d.png',k)),k)
    end
end

function saveWindow(fig,file,k)
    for attempt = 1:3
        drawnow
        exportapp(fig,file)
        rgb = imread(file);
        [h,w,~] = size(rgb);
        assert(w>=1920 && h>=1080 && abs(9*w-16*h)<=9,'请检查屏幕缩放比例。')
        edge = double(rgb(round(.06*h),round([.01 .99]*w),:));
        if any(abs(edge-reshape([18 49 73],1,1,3))>=16,'all'), continue, end
        button = double(rgb(round(.06*h),round((640+430*(k-1))*w/1920),:));
        if any(abs(button-reshape([183 71 9],1,1,3))>=22,'all'), continue, end
        % 分数缩放时仅复制外沿补足 16:9，再将完整窗口等比缩小。
        if w~=1920 || h~=1080
            n = ceil(max(w/16,h/9));
            x = (1:16*n)-floor((16*n-w)/2);
            y = (1:9*n)-floor((9*n-h)/2);
            rgb = rgb(max(1,min(h,y)),max(1,min(w,x)),:);
            imwrite(imresize(rgb,[1080 1920]),file)
        end
        fprintf('record=%d source=%dx%d output=1920x1080\n',k,w,h)
        return
    end
    error('标题栏或选中按钮未完整导出。')
end
