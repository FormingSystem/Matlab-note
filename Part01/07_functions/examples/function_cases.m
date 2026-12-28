function cases = function_cases
% 从随书脚本和同目录的函数文件取出图窗两侧的实际源码。
% SPDX-License-Identifier: Apache-2.0
    base = fileparts(mfilename('fullpath'));
    script = fileread(fullfile(base,'function_calls.m'),'Encoding','UTF-8');
    script = strrep(script,sprintf('\r\n'),newline);
    [head,body] = regexp(script,'(?m)^%% ([^\n]+)\n% 文件 (\w+\.m)\n','tokens','split');
    notes = {
        '局部名 x 接收 3，函数交回 9。调用处的 a 仍为 3。'
        '调用处的 x 和 y 仍是 8 和 12。只有 b 接收了结果 9。'
        '先把 4 写回 a。再次调用时传入的是 4，得 16。'
        '没有输入，只有一个输出。这个输出有一行三列。'
        '第一行的 9 由函数体中的 disp 显示。调用末尾的分号没有隐藏它。'
        '调用要求接收一个值。定义行没有输出名，不能把屏幕上的字当作返回值。'
        '函数先算中点，先交回的却是跨度。只接一项仍取第一个输出。'
        '第一个输入是 8，第二个是 2。第一个输出为负 6，交给左边第一位 c。'
        '第一次传入 3，交回 9，外层再加 1。第二次传入 10。'
        '第一句回显 9。第二句没有回显，ans 仍更新为 16。最后一项 25 写入 b。'
        '一次传入一整行或一整列，结果保留输入的形状。'
        '先看左上角。矩阵平方得到 7，逐元素平方得到 1。标量试不出这个差别。'
        '读帮助首行，再看路径末尾是否为文件名。完整路径请在自己的命令窗口核对。'
        '同名变量存在时取第 2 项，得到 8。清除本例的变量后调用函数，得到 4。'
        '函数体计算中点时需要 hi。只传了一个输入，读不到第二个值。'
        '条件为假，越过赋值语句。调用处却在等一个结果。'
        '初值照顾负数和零。正数进入分支，覆盖初值。'
        '先显示帧号、通道号，再显示结果尺寸。两个数合在一个行向量里。'
        '首行的 2 是帧号，3 是通道号。后两次都没有连续两帧达标。'
        '函数声明了一个输出。先接收整行，再用下标取出两个数。'
        '第一列仍是调用前的 9。局部的 x 变成 7，调用处由 y 接收。'
        '先确定两个实参 2 和 8，跨度交给 b，中点交给 a。'
        '第一个结果碰巧正确。函数体把每次传入的值都换成了 2。'
        '去掉固定赋值以后，两个输入分别得到 3 和 6。'
        '功率单位为瓦。三笔电流换成列向量后，三个结果也按列排列。'
        '第一列是本路首报的原帧号，第二列是本路有效笔数。每行独立调用一次。'
        '没有输入，也没有返回值。屏幕上的文字是函数体中的 disp 显示的。'
    };
    assert(isempty(body{1}) && numel(notes)==numel(head),'请检查清单号、文件名和读图提示。')
    cases = repmat(struct('label','','file','','source','','call','','note',''),numel(head),1);
    for n = 1:numel(head)
        c = head{n};
        assert(startsWith(c{1},sprintf('【%02d】',n)))
        text = fileread(fullfile(base,c{2}),'Encoding','UTF-8');
        cases(n).label = c{1};
        cases(n).file = c{2};
        cases(n).source = strtrim(strrep(text,sprintf('\r\n'),newline));
        % 试错行在整份脚本中保留为注释，图窗逐段运行时单独启用。
        cases(n).call = regexprep(strtrim(body{n+1}),'(?m)^%! ','');
        cases(n).note = notes{n};
    end
end
