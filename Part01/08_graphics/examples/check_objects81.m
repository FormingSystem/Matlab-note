function logText = check_objects81(mode)
% 逐段复算清单，核对命令窗口回显、图窗归属、坐标和线宽。
% check_objects81('write-logs') 通过后更新随书日志。
% SPDX-License-Identifier: Apache-2.0
    if nargin < 1
        mode = 'check';
    end
    assert(any(strcmp(mode,{'check','write-logs'})),'请选择 check 或 write-logs。')
    base = fileparts(mfilename('fullpath'));
    source = fileread(fullfile(base,'objects81.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    titles = regexp(source,'(?m)^%% (【\d+】[^\n]+)','tokens');
    assert(numel(titles)==10,'请检查 8.1 清单标题。')
    expected = {
        [0 4 6; 2 6 1; 5 8 4]
        {logical([1 1]), [0 4; 2 6; 5 8]}
        [9 6 3]
        logical([1 1; 0 1])
        logical([1 1; 1 0])
        logical([1 1; 0 1; 1 1])
        logical([1 1 1; 1 1 0; 0 0 0])
        logical([1; 0; 1])
        true
        {[0 3; 1 1; 4 5], true}
    };
    previous = get(groot,'CurrentFigure');
    windows = findall(groot,'Type','figure');
    defaults = get(groot,'default');
    oldFormat = format;
    restoreFormat = onCleanup(@() format(oldFormat));
    format short
    format compact
    blocks = cell(1,numel(expected));
    for n = 1:numel(expected)
        preview = object_case(n,'preview');
        [code,output,panels] = object_case(n);
        assert(strcmp(preview,code) && contains(source,code), ...
            '清单 %d 的预览与执行代码不一致。',n)
        assert(strcmp(output,reference(expected{n})),'清单 %d 的回显不符。',n)
        checkPlots(n,panels)
        assert(isequal(windows,findall(groot,'Type','figure')) && ...
            isequal(previous,get(groot,'CurrentFigure')) && ...
            isequaln(defaults,get(groot,'default')), ...
            '清单 %d 改变了原有图窗或图形默认值。',n)
        blocks{n} = [titles{n}{1} newline output];
    end
    header = sprintf(['8.1　图窗、坐标轴和曲线对象\nMATLAB R%s (%s)\n\n' ...
        '在独立函数工作区中逐段执行 objects81.m。以下为各段 disp 的原始回显。'], ...
        version('-release'),computer('arch'));
    logText = [header newline newline strjoin(blocks,[newline newline]) newline];
    if strcmp(mode,'write-logs')
        target = fullfile(base,'..','assets','objects81.txt');
        file = fopen(target,'w','n','UTF-8');
        assert(file~=-1,'无法打开日志文件。')
        closeLog = onCleanup(@() fclose(file));
        fprintf(file,'%s',logText);
    end
    fprintf('OBJECTS81_OK sections=%d\n',numel(expected))
end

function text = reference(values)
    % 逐块比较 disp 产生的原始缩进。逻辑值与普通数值的列宽不同。
    if ~iscell(values)
        values = {values};
    end
    rows = cell(size(values));
    for k = 1:numel(values)
        rows{k} = evalc('disp(values{k})');
    end
    text = regexprep([rows{:}],'[\r\n]+$','');
end

function checkPlots(n,p)
    counts = [1 1 1 2 2 1 0 1 1 1];
    assert(numel(p)==counts(n),'清单 %d 的图窗个数不符。',n)
    for k = 1:numel(p)
        if (n==4 && k==1) || (n==5 && k==2) || n==8
            assert(isempty(p(k).x) && isempty(p(k).y) && isempty(p(k).width), ...
                '清单 %d 的第 %d 个坐标轴应当为空。',n,k)
            continue
        end
        xy = [0 4; 2 6; 5 8];
        if n==6
            xy = [0 6; 2 1; 5 4];
        elseif n==10
            xy = [0 3; 1 1; 4 5];
        end
        width = get(groot,'DefaultLineLineWidth');
        if n==3
            width = 3;
        end
        assert(isequal(p(k).x,xy(:,1)) && isequal(p(k).y,xy(:,2)) && ...
            isequal(p(k).width,width),'清单 %d 的第 %d 个坐标轴与预测不符。',n,k)
    end
end
