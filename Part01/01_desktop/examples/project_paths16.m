function fig = project_paths16(record,folder)
% project_paths16('meter_first16') 或 project_paths16('project_move16') 回放日志。
% 指定不存在的目录作为第二个参数时，导出一张完整图窗。
% SPDX-License-Identifier: Apache-2.0
    record = validatestring(record,{'meter_first16','project_move16'});
    data = fullfile(fileparts(mfilename('fullpath')),'..','assets');
    raw = fileread(fullfile(data,[record '.txt']),'Encoding','UTF-8');
    lines = strip(splitlines(string(raw)));
    paths = lines(startsWith(lines,"<lab>\") & endsWith(lines,".m"));
    values = regexp(raw,'(?m)^(answer|second|again|z13) =\s*([\d.]+)','tokens');
    if strcmp(record,'meter_first16')
        assert(numel(paths)==6 && isequal(paths(1:2),paths(5:6)))
        assert(numel(values)==5 && contains(raw,"未找到 'scale_temp'。") ...
            && contains(raw,'NEW_SESSION PASS'))
        heading = '打开工程、关闭工程和重新计算';
        sub = '第一次与另启 MATLAB 后，两次查到的都是这两份文件';
        action = {'第一次调用','换一个输入','关闭后读旧值','另启 MATLAB 再算'};
        command = {'answer = app_main(4)','second = app_main(7)','answer','again = app_main(4)'};
        result = cellfun(@(v) v{2},values([1 2 3 5]),'UniformOutput',false);
        detail = {'调用入口，换算读数','再次调用，写入另一个变量', ...
                  '此时已找不到 scale_temp','没有上次的变量，重新得到 8'};
        footer = '关闭后读到 8，只能说明旧值还在。最后一行从新会话的工程文件开始，重新执行了换算。';
    else
        assert(numel(paths)==2 && numel(values)==2 && contains(raw,'MOVE PASS'))
        heading = '把 App 和 Sensor 一起迁到新位置';
        sub = '只打开新 App，核对入口与换算函数所在的两个目录';
        action = {'第一次调用','换一个输入'};
        command = {'z13 = desk13_app(400)','z13 = desk13_app(125)'};
        result = cellfun(@(v) [v{2} ' V'],values,'UniformOutput',false);
        detail = {'400 码对应 800 mV','125 码对应 250 mV'};
        footer = '两条路径都经过“迁移复算 Pair”。若有一条指向旧目录，即使电压相同也不能确认迁移成功。';
    end
    scale = 1;
    if nargin == 1
        screen = get(groot,'ScreenSize');
        scale = min([1,(screen(3)-64)/1920,(screen(4)-130)/1080]);
    else
        assert(~isfolder(folder) && ~isfile(folder),'请指定尚不存在的导出目录。')
        [ok,msg] = mkdir(folder);
        assert(ok && isempty(msg))
    end
    box = @(r) round(scale*r);
    navy = '#123149'; teal = '#006961'; white = '#FFFFFF';
    gray = '#ECF2F6'; ink = '#435D72'; pale = '#E1F4F0'; amber = '#9D3B05';
    fig = uifigure('Name',heading,'Visible','off','Resize','off', ...
        'Position',box([24 48 1920 1080]),'Color',gray);
    label([0 956 1920 124],'',1,navy,navy);
    label([46 970 1400 96],heading,47,white,navy);
    label([1590 975 300 83],'实测日志回放',33,white,navy);
    label([40 610 1840 311],'',1,white,white);
    label([74 823 1755 81],sub,38,teal,white);
    for j = 1:2
        y = 823-86*j;
        label([76 y 360 80],sprintf('which 结果 %d',j),33,ink,white);
        label([423 y 1420 80],char(paths(j)),36,navy,white);
    end
    label([40 150 1840 432],'',1,white,white);
    cols = [75 466 1070 1316];
    widths = [385 589 225 555];
    names = {'操作','命令窗口输入','读到的值','这一行说明什么'};
    for j = 1:4
        label([cols(j) 497 widths(j) 78],names{j},33,ink,white);
    end
    step = 328/numel(action);
    for j = 1:numel(action)
        y = 491-step*j;
        label([cols(1) y widths(1) step-5],action{j},33,navy,white);
        line = label([cols(2) y widths(2) step-5],command{j},39,navy,white);
        line.FontName = 'Consolas';
        value = label([cols(3)-28 y widths(3) step-5],result{j},37,teal,pale);
        value.HorizontalAlignment = 'center';
        label([cols(4) y widths(4) step-5],detail{j},32,navy,white);
    end
    label([46 72 1840 69],footer,32,amber,gray);
    label([46 5 1840 66],['记录取自 ' record '.txt。<lab> 代替本机练习目录，路径分隔符按 Windows 显示。'],29,ink,gray);
    if nargin == 1
        fig.Visible = 'on';
    else
        save_project_window16(fig,fullfile(folder,[record '.png']))
        fig = [];
    end

    function h = label(rect,text,size,fg,bg)
        h = uilabel(fig,'Position',box(rect),'Text',text,'FontName','Microsoft YaHei UI', ...
            'FontColor',fg,'BackgroundColor',bg,'Interpreter','none', ...
            'FontSize',max(1,size*scale),'FontWeight','bold');
    end
end
