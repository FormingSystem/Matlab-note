function [blocks,outputs,logText] = check_records91()
% 一个输出只取清单。两个以上输出或不接收输出时复算每节及整份脚本。
% SPDX-License-Identifier: Apache-2.0
    path = fullfile(fileparts(mfilename('fullpath')),'records91.m');
    src = strrep(fileread(path,'Encoding','UTF-8'),sprintf('\r\n'),newline);
    pieces = regexp(src,'(?m)^%% ','split');
    notes = {
        '第一行是结构体本身的尺寸。第二行依次是位置、毫秒数、甲路与乙路的毫安数。'
        '先读三种类型，再看前两项的行列数。数值 42 没有保存原来的字宽。'
        '依次命中零、一、两条。只有第二次打印了编号。'
        '旧位置现在是 0043。重查 0042 命中零条，0043 的 8 mA 得以保留。'
        '前三行取自文件清单。末行是工作区的单位，未写入文件。'
        '首行是变量数和是否有 d。后两行依次检查顶层是否有 tag 和 n。'
        '首行对照工作区和选读值。第二行中，副本改成 6，磁盘读回仍是 8。'
        '第一行只装入 x。第二行才把 y 从 1 改回文件里的 7。'
        '工作区有 y，读取结果却没有这个字段。缺名时没有把旧值当成本次读数。'
        '磁盘只剩 x。中间的 0 表示文件不含 y，工作区仍保留 7。'
        '依次读 x 的元素数、x、y 和 z。旧向量已被标量替换。'
        '依次查新 A、是否仍有 B 和独立变量 n。替换单位是整个 d。'
        '两条路径都读到 8。拆开后顶层既没有 d，也没有更深一层的 A。'
        '依次是工作区 A、字段 d.A、文件 A、保留的 n 和文件里有无 tag。'
        '按编号找到 2 ms 的那一帧。甲路缺测，乙路 7 mA。下一帧乙路为零。'
        '两次回读都和写入时相同。编号 0042 却只有第一轮能找到。'
        '新 a 的值正确，但文件已没有 b。对照上一次写入的变量名。'
        '新 a 与旧 b 都应能读回。只查第一项会漏掉文件被整体替换的问题。'
        '编号 0100 在第二个位置，读数确实为零。末行是编号 0099 的命中数。'
    };
    assert(isempty(pieces{1}) && numel(pieces)==numel(notes)+1)
    for i = 1:numel(notes)
        rows = splitlines(strtrim(pieces{i+1}));
        assert(startsWith(rows{1},sprintf('【%02d】',i)))
        blocks(i) = struct('label',rows{1},'code',strjoin(rows(2:end),newline),'note',notes{i});
    end
    if nargout == 1
        return
    end
    expected = {
        '1 1 2 2 NaN 7'
        'char string double 1 4 1 1 42'
        '0 1 0043 2'
        '1 1 1 0043 0 8'
        'x double 1 3 mA'
        '2 1 0 1'
        '0 8 0 0 6 8 7'
        '8 1 8 7'
        '7 0 no y'
        '6 0 7'
        '1 6 7 4'
        '6 0 1'
        '8 8 0 0'
        '2 8 8 1 0'
        '0042 2 NaN 7 0'
        '1 0'
        '9 0'
        '9 5'
        '0100 2 0 0'
    };
    logText = sprintf('9.1 结构体与 MAT 文件存取\nMATLAB R%s，records91.m 分节实测\n',version('-release'));
    for i = 1:numel(blocks)
        outputs{i} = run_record_block(blocks(i).code);
        assert(strcmp(regexprep(outputs{i},'\s+',' '),expected{i}), ...
            '%s 回显异常：%s',blocks(i).label,outputs{i})
        logText = [logText newline blocks(i).label newline outputs{i} newline]; %#ok<AGROW>
    end
    complete = run_record_block(src);
    assert(strcmp(regexprep(complete,'\s+',' '),strjoin(expected.',' ')), ...
        '整份执行时的回显与分节不符。')
    fprintf('RECORDS91_OK sections=%d\n',numel(blocks))
end
