function [blocks,outputs,logText] = check_exports96()
% 一个输出只取清单。两个以上输出或不接收输出时复算每节及整份脚本。
% SPDX-License-Identifier: Apache-2.0
    path = fullfile(fileparts(mfilename('fullpath')),'exports96.m');
    notes = {
        '甲路原文是 NA，乙路实测为 7 毫安。最后一行的 6 是甲路估计值。'
        '星号标出字段边界。宽度不够就向右伸展，原值没有被截短。'
        '同一个值先按小数位、再按有效数字和科学计数法输出。末行含百分号。'
        '前两行是返回类型。最后一行把标签里的百分号也当作普通文字输出。'
        '屏显的 5.00 达到门限，原值 4.996 仍在门限以下。最后一行是两种判断。'
        '先取完整的第一列，再取第二列。每消耗两个数，格式就从头开始。'
        '转置后输入矩阵每列一帧。横线下方的输出每行一帧。'
        '第二轮只剩下 3。换行符没有执行，下一次打印紧跟在等号后面。'
        '每次循环只用一行。第二行的 NA 仍是文字，第三行的 0 是实测值。'
        '只读打开失败，文件标识符为负一。第二个数说明 MATLAB 给出了原因。'
        '第一行给出字节数与关闭状态。空行下方是读回的文件内容。'
        '汉字甲占三个 UTF-8 字节，后面还有逗号和数字。三个字符共五个字节。'
        '第二次从末尾续写，第三次清空后重写。每行都是当时文件的全部内容。'
        '第一行是变量名。编号在文件里保留了前导零，列名注明了时间单位。'
        '第一列是写出的行名。双引号让标签中的分号留在同一格内。'
        '先写一帧，再追加两帧。文件只有一个表头，末行仍是第三帧。'
        '文件中的两个编号不同。自动推断成数值后都变为 42，指定文本后重新分开。'
        '第 2 帧原文为 NA，按缺测约定读成 NaN。第 3 帧的零仍是数值零。'
        '每行五项依次是编号、甲路原文、乙路原文、甲路估计和标记。'
        '上方是完整 CSV。末行两个 1 分别表示 CSV 和 MAT 都已生成。'
        '第一行是回读的第二帧。第二行依次核对表头、编号与包含缺失位置的整表。'
        '先读甲路估计。四项判断核对原表、填补位置、估计值和规则。'
        '从左至右查编号、甲路原文、估计与标记。只有第二项发现改动。'
        '第三行显示的误差恰好是上限。对照末两行更精细的误差与上限。'
        '首行两个星号之间有六个位置。第二行虽然只要求三位宽，仍写全了数值。'
        '横线上方首行是两个时刻，次行是两个读数。下方每行一帧。'
        '原文、编号和温度都通过核对。第二条数据仍保留原文 0.0。'
    };
    expected = {
        '0042 A=NA B=7 mA A_est=6 mA'
        '* 7.85* *7.85 * *+07.85* *7.85* 7.846'
        '12.35 12.3 1.23e+01 003 75%'
        'char string 50%: 2.5 V'
        '4.996 5.00 0 1'
        '1,2 3,10 20,30'
        '1,2 3,10 20,30 --- 1,10 2,20 3,30'
        'X=1 Y=2 X=3 Y=END'
        '0041,2,5 0042,NA,7 0043,8,0'
        '-1 1'
        '7 0 0042,7'
        '3 5 1'
        'A AB C'
        'tag,ms 0041,0 0042,2'
        'Row;tag;V "R1";"A;1";2 "R2";"B";3'
        'ms,V 0,2 1,4 3,8'
        'tag,ms 0042,0 42,1 double string 1 0'
        'ms,A 0,2 2,NA 3,0 NA 1 0'
        '0041 2 5 NaN 0 0042 NA 7 6 1 0043 8 0 NaN 0 0044 5 NA NaN 0 0045 9 4 NaN 0'
        'tag,ms,A_mA,B_mA,est_mA,used 0041,0,2,5,NaN,0 0042,2,NA,7,6,1 0043,3,8,0,NaN,0 0044,6,5,NA,NaN,0 0045,8,9,4,NaN,0 1 1'
        '0042 NA 7 6 1 1 1'
        '6 1 1 1 1'
        '1 0 1 1'
        '2.35 0.0044 0 2.346 0.0004 1 0.062 0.0005 0 0.00050000000000000044 0.00050000000000000001'
        '* 3.50* *12.50* 3.500'
        '0:2 6:9 --- 0:6 2:9'
        'tag,raw_C 008,23.125 009,0.0 1 1 1'
    };
    [blocks,outputs,logText] = check_data_sections(path,notes,expected, ...
        '9.6 格式化输出、写回与回读',nargout~=1,fileparts(path));
    if nargout ~= 1
        % 字段宽度和结尾的换行也是本节的教学结果，须逐字符比较。
        assert(strcmp(outputs{2},sprintf('* 7.85*\n*7.85 *\n*+07.85*\n*7.85*\n7.846')))
        assert(strcmp(outputs{8},sprintf('X=1 Y=2\nX=3 Y=END')))
        assert(strcmp(outputs{25},sprintf('*  3.50*\n*12.50*\n3.500')))
        checkPair(fileparts(path))
        checkClose(blocks(11).code,blocks(12).code)
        fprintf('EXPORTS96_OK sections=%d\n',numel(blocks))
    end
end

function checkPair(folder)
% 两种介质都要和写前记录核对。仅将两份读回结果互比会漏掉共同错误。
    [T,rule] = five96();
    file = fullfile(folder,'frames96.csv');
    expected = [
        "tag,ms,A_mA,B_mA,est_mA,used"
        "0041,0,2,5,NaN,0"
        "0042,2,NA,7,6,1"
        "0043,3,8,0,NaN,0"
        "0044,6,5,NA,NaN,0"
        "0045,8,9,4,NaN,0"];
    raw = readlines(file,'Encoding','UTF-8','EmptyLineRule','skip');
    assert(isequal(raw,expected))
    opts = detectImportOptions(file,'Encoding','UTF-8');
    opts = setvartype(opts,[1 3 4],'string');
    opts = setvartype(opts,[2 5 6],'double');
    U = readtable(file,opts);
    S = load(fullfile(folder,'frames96.mat'),'T','rule');
    assert(isequaln(T,U,S.T) && isequal(rule,S.rule))
    assert(isequal(T.Properties.VariableNames,U.Properties.VariableNames))
    assert(T.est_mA(2)==6 && T.used(2)==1 && nnz(T.used)==1)
    assert(all(isnan(T.est_mA(T.used==0))))
    swapped = U;
    swapped{:,3:4} = U{:,4:-1:3};
    assert(~isequaln(swapped,T))
end

function checkClose(normal,guarded)
% 使用清单自身的出错路径。只在本次独立临时文件上注入一次可识别的错误。
    for src = {normal,guarded}
        testFile = [tempname '.txt'];
        undo = onCleanup(@() removeFile(testFile));
        code = strrep(src{1},"p = [tempname '.txt'];","p = testFile;");
        code = regexprep(code,'n = fprintf\(id,','error(''Book:Probe'',''test''); n = fprintf(id,');
        ids = openedFiles;
        caught = false;
        try
            failWrite(char(code),testFile)
        catch problem
            if ~strcmp(problem.identifier,'Book:Probe')
                rethrow(problem)
            end
            caught = true;
        end
        assert(caught && isfile(testFile) && isequal(ids,openedFiles))
        clear undo
    end
end

function failWrite(code,testFile)
    evalc(code);
end

function removeFile(file)
    if isfile(file)
        delete(file)
    end
end
