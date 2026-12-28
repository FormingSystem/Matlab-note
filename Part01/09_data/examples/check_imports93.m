function [blocks,outputs,logText] = check_imports93()
% 一个输出只取清单。复算时从脚本旁读取示例文件，检查后恢复原目录。
% SPDX-License-Identifier: Apache-2.0
    path = fullfile(fileparts(mfilename('fullpath')),'imports93.m');
    notes = {
        '先看 3 行、2 个变量。原来的 0042 和 42 都变成 42，电压仍为 0 和 3。'
        '读完才转为字符串，两次都得到 42。末行的 1 表示两个编号已经无法区分。'
        'TextType 决定文本怎样存。这里编号仍被认作 double，首项为 42。'
        '第一列叫 tag，推断为 double。第 1 行是列名，从第 2 行一直读到末尾。'
        'T 的编号仍是数值，U 的编号是字符串。末行的 0 表示前两个编号不同。'
        '只选 tag，得到 3 行 1 个变量。首项仍有两个前导零。'
        '第 2 行写列名。第二列叫 A，推断为字符。数据从第 3 行开始。'
        '列名在第 1 行，单位行未指定。表有 5 行 4 个变量，最后的 1 表示单位列表为空。'
        '甲路单位为 mA。编号 0042 的甲路缺测。下一帧乙路的 0 是真零。'
        '三项原文中，只有第二项正好是 NA。第三项是 8x，须另查。'
        '默认填充后，NA 和 8x 都成了 NaN。只看结果已经无法分辨原因。'
        '上面是第 3、4 行的读数。加入第 5 行后，末尾的 1 确认捕获了导入错误。'
        '先看表名。前两个尺寸属于 Info，后两个属于 Meter。末行是 Meter 的第一列名。'
        'A2 是字符，保留了 0042。B2 是数值 42，显示格式补的零没有进入读数。'
        '表有 2 行 3 个变量。tag 是字符串，shown 是数值。最后两行来自同一行记录。'
        '两列都转成了字符串。第一行的 0042 与 42 长度不同，比较结果为假。'
        '前两个 1 说明编号和单位都对。末行的 0 揭示默认读法丢了前导零。'
        '逐格相符时输出 1。编号 0043 的乙路读数为 0 mA。'
        '乙路最早观测到越限的是 0042。时刻为 2 ms，甲路缺测，乙路为 7 mA。'
        '左上角从 B2 开始。第一行是 42 和 0，右下角的 5 来自 C3。'
        '严格按文本匹配，只有第 1 行是 0042。对应电压为 0 V。'
        '按文件顺序读三个编号。末行是对应的毫瓦数，第二条记录仍在，功率缺测。'
    };
    expected = {
        '3 2 double 42 0 42 3 43 5'
        '42 42 1'
        'double 42'
        'tag double 1 2 Inf'
        'double string "0042" "42" "0043" 0'
        '3 1 tag 0042'
        '2 A char 3 Inf'
        '1 0 3 Inf 5 4 1'
        'mA 0042 2 NaN 7 3 8 0'
        '"2" "NA" "8x" 0 1 0'
        'fill 2 NaN NaN'
        '2 NaN 1'
        '"Info" "Meter" 1 2 2 3 tag'
        'char 0042 double 42'
        '2 3 string double 0042 42'
        '"0042" "42" "0043" "43" 0'
        '5 4 1 1 0'
        '1 0043 0'
        '0042 2 NaN 7'
        '2 2 42 0 5'
        '1 0'
        '"007" "7" "010" 0 NaN 20'
    };
    [blocks,outputs,logText] = check_data_sections(path,notes,expected, ...
        '9.3 CSV、Excel 与导入选项',nargout~=1,fileparts(path));
    if nargout ~= 1
        fprintf('IMPORTS93_OK sections=%d\n',numel(blocks))
    end
end
