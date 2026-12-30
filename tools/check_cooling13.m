function output = check_cooling13(folder)
% 核对 1.3 的文件摘录、表的行数、图层与只改最后一笔的结果。
% 空参数只核对随书日志。给定未使用的目录时另存日志与图窗。
% SPDX-License-Identifier: Apache-2.0
    root = fileparts(fileparts(mfilename('fullpath')));
    source = fullfile(root,'Part01','00_intro','examples','cooling_demo.m');
    script = strrep(fileread(source,'Encoding','UTF-8'),sprintf('\r\n'),newline);
    % 日志保留表头下的空行。隔离上一份清单的精度和行距设置。
    previousFormat = format;
    restoreFormat = onCleanup(@() format(previousFormat)); %#ok<NASGU>
    format short
    format loose
    entry = findall(groot,'Type','figure');
    visible = get(groot,'DefaultFigureVisible');
    restore = onCleanup(@() finish(entry,visible)); %#ok<NASGU>
    set(groot,'DefaultFigureVisible','off')
    if nargin==0
        folder = '';
    else
        assert(~isfile(folder) && ~isfolder(folder))
        [ok,~,id] = mkdir(folder);
        assert(ok && isempty(id))
    end
    output = sprintf('MATLAB R%s　1.3 降温脚本对照实测\n',version('-release'));
    output = [output replay(script,29,folder)];
    alt = strrep(script,'[80 50 35 29]','[80 50 35 27]');
    assert(~strcmp(script,alt))
    output = [output replay(alt,27,folder)];
    if isempty(folder)
        saved = fullfile(root,'Part01','01_desktop','assets','cooling_read.txt');
        assert(strcmp(strrep(fileread(saved,'Encoding','UTF-8'),sprintf('\r\n'),newline),output))
    else
        fid = fopen(fullfile(folder,'cooling_read.txt'),'w','n','UTF-8');
        assert(fid>0)
        fprintf(fid,'%s',output);
        fclose(fid);
    end
    disp('COOLING13_OK')
end

function part = replay(source,last,folder)
    % 在本函数单独的工作区执行原文件，变式只替换内存中的末笔读数。
    [time_min,observed_C,predicted_C,error_C,steps,ratio,results] = deal([]);
    [F,ax,model,seen,ambient] = deal([]);
    raw = evalc(source);
    assert(isequal(steps,0:3) && ratio==0.5 && observed_C(end)==last)
    assert(isequal(results{:,:},[0 80 80 0;10 50 50 0;20 35 35 0;30 last 27.5 last-27.5]))
    assert(isequal(results.Properties.VariableNames, ...
        {'time_min','observed_C','predicted_C','error_C'}))
    assert(ax.Parent==F && model.Parent==ax && seen.Parent==ax && ambient.Parent==ax)
    assert(isequal(model.XData,time_min) && isequal(model.YData,predicted_C))
    assert(isequal(seen.XData,time_min) && isequal(seen.YData,observed_C))
    assert(ambient.Value==20 && ~ishold(ax) && numel(findobj(ax,'Type','line'))==2)
    assert(isequal(string(ax.Legend.String(:)),["模拟读数";"模型预测";"环境温度"]))
    lab = findobj(ax,'Type','text','String',sprintf('%g °C',last));
    ref = findobj(ax,'Type','text','String','27.5 °C');
    assert(isscalar(lab) && isscalar(ref))
    assert(abs(lab.Position(1)-30.9)<1e-12 && abs(ref.Position(1)-30.9)<1e-12)
    assert(lab.Position(2)==last+3*sign(last-27.5) && ref.Position(2)==27.5-3*sign(last-27.5))
    wrong = table(time_min,observed_C,predicted_C,error_C);
    assert(isequal(size(wrong),[1 4]) && isequal(size(wrong.observed_C),[1 4]))
    part = sprintf(['\n【末次读数 %g °C】\n%s\n' ...
        '去掉四个转置后，表为 %d 行 %d 个变量，读数变量为 %d 行 %d 列。\n' ...
        '保留转置后，表为 %d 行 %d 个变量。\n' ...
        '末次读数和预测的纵坐标为 %g、%g，文字起点的纵坐标为 %g、%g。\n'], ...
        last,regexprep(regexprep(raw,'^\n+|\n+$',''),'[ \t]+(?=\n|$)',''),size(wrong),size(wrong.observed_C), ...
        size(results),seen.YData(end),model.YData(end),lab.Position(2),ref.Position(2));
    if last==27 && ~isempty(folder)
        set(F,'Units','pixels','Position',[40 40 1280 720], ...
            'PaperUnits','inches','PaperPosition',[0 0 16 9])
        print(F,fullfile(folder,'cooling_changed.png'),'-dpng','-r120')
    end
    close(F)
    assert(~isgraphics(F))
end

function finish(entry,visible)
    set(groot,'DefaultFigureVisible',visible)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
