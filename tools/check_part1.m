function check_part1(mode)
%CHECK_PART1 在独立 MATLAB 批处理会话中复核导论至第 9 章和综合实验 M。
% 第 10 章基础与符号路线另行复验，见 tools/VERIFICATION.md。
% 默认只做复验。check_part1('write-logs') 在全部通过后更新各章的实测摘录。
% SPDX-License-Identifier: Apache-2.0
    arguments
        mode (1,1) string {mustBeMember(mode,["check","write-logs"])} = "check"
    end
    root = fullfile(fileparts(fileparts(mfilename('fullpath'))),'Part01');
    labs = fullfile(fileparts(root),'review','first_edition');
    original = pwd;
    hidden = get(groot,'defaultFigureVisible');
    restoreDir = onCleanup(@() cd(original)); %#ok<NASGU>
    restoreFigures = onCleanup(@() set(groot,'defaultFigureVisible',hidden)); %#ok<NASGU>
    set(groot,'defaultFigureVisible','off')

    % 第一列指向实验目录。复习实验的脚本编号沿用第一版，和现行章号独立。
    cases = {
        fullfile(root,'00_intro'),        'cooling_log.txt',  @cooling_check,    '导论　温差与降温预测',    'COOLING_OK'
        fullfile(root,'01_desktop'),      'run_log.txt',      @desktop_check,    'P01　命令窗口与脚本',    'P01_OK'
        fullfile(labs,'variables'),   'run_log.txt',      @type_check,       '复习　语句、数据与逻辑判断',  'P02_OK'
        fullfile(labs,'expressions'),     'run_log.txt',      @expression_check, '复习　数学表达式',        'P03_OK'
        fullfile(labs,'arrays'),       'run_log.txt',      @array_check,      '复习　数组、矩阵与索引',  'P04_OK'
        fullfile(labs,'programming'),  'run_log.txt',      @program_check,    '复习　程序设计与调试',    'P05_OK'
        fullfile(labs,'graphics'),     'run_log.txt',      @graphics_check,   '复习　二维绘图与三维曲面','P06_OK'
        fullfile(labs,'data'),         'run_log.txt',      @data_check,       '复习　数据文件的读写与处理','P07_OK'
        fullfile(labs,'alarm'),        'handoff_log.txt',  @handoff_check,    '综合练习　三份记录的首报','HANDOFF_OK'
    };
    % 在导论检查切换到示例目录前调用同目录的独立复验程序。
    check_cooling13;
    firstLog = first_reading_check(root);
    disp('FIRST_READING_OK')
    checkDesktopFiles(root)
    checkProjects78(root)
    logs = cell(size(cases,1),1);
    for k = 1:numel(logs)
        runCase = cases{k,3};
        caseRoot = fileparts(cases{k,1});
        body = evalc('runCase(caseRoot)');
        assert(~contains(body,{fileparts(root),tempdir},'IgnoreCase',true),'请先移除日志中的本机路径')
        % R2026b 的 table 可能带有单独一行的操作链接。先去掉按钮，保留数据。
        body = regexprep(body, ...
            '(?m)^\t<a href="matlab:matlab\.internal\.math\.edMsgPublish\([^"\r\n]*\)">使用 Copilot 获取洞察</a>\r?\n','');
        % 类型名随命令窗口的帮助链接一起返回，纯文本只留可见文字。
        body = regexprep(body,'<a href="matlab:[^>]*>|</a>','');
        body = regexprep(body,'[ \t\r]+\n','\n');
        body = regexprep(body,'\n+','\n');
        body = strrep(body,'【',[newline '【']);
        logs{k} = sprintf('%s\nMATLAB R%s（%s）实测摘录，命令与关键输出按实验分组。\n\n%s\n', ...
            cases{k,4},version('-release'),computer('arch'),strtrim(body));
        disp(cases{k,5})
    end
    % 各实验入口再在独立函数工作区执行一次，保留脚本原样回显。
    labLogs = cell(8,1);
    for k = 1:8
        cd(fullfile(cases{k+1,1},'examples'))
        script = sprintf('p%02d_lab',k);
        body = run_lab(script);
        assert(~contains(body,{fileparts(root),tempdir},'IgnoreCase',true), ...
            '实验输出包含本机路径，请核查 %s',script)
        body = regexprep(body,'<a href="matlab:[^>]*>|</a>','');
        body = regexprep(body,'[ \t\r]+\n','\n');
        labLogs{k} = sprintf('MATLAB R%s (%s)\n>> %s\n%s\n', ...
            version('-release'),computer('arch'),script,strtrim(body));
        fprintf('LAB_OK %s\n',script)
    end
    % 每项在独立工作区运行。复习材料与本章顺读日志分开。
    valuesLog = run_lab(fullfile(root,'02_basics','examples','check_values.m'));
    assert(contains(valuesLog,'VALUES_OK sections=14'))
    disp('VALUES_OK sections=14')
    relationsLog = run_lab(fullfile(root,'03_logic','examples','check_relations.m'));
    assert(contains(relationsLog,'RELATIONS_OK sections=8'))
    disp('RELATIONS_OK sections=8')
    truthLog = run_lab(fullfile(root,'03_logic','examples','check_truth.m'));
    assert(contains(truthLog,'TRUTH_OK sections=8'))
    disp('TRUTH_OK sections=8')
    evaluationLog = run_lab(fullfile(root,'03_logic','examples','check_evaluation.m'));
    assert(contains(evaluationLog,'EVALUATION_OK sections=8'))
    disp('EVALUATION_OK sections=8')
    groupingLog = run_lab(fullfile(root,'03_logic','examples','check_grouping.m'));
    assert(contains(groupingLog,'GROUPING_OK sections=9'))
    disp('GROUPING_OK sections=9')
    reductionLog = run_lab(fullfile(root,'03_logic','examples','check_reduction.m'));
    assert(contains(reductionLog,'REDUCTION_OK sections=12'))
    disp('REDUCTION_OK sections=12')
    choiceLog = run_lab(fullfile(root,'03_logic','examples','check_choice.m'));
    assert(contains(choiceLog,'CHOICE_OK sections=15'))
    disp('CHOICE_OK sections=15')
    orderLog = run_lab(fullfile(root,'03_logic','examples','check_order.m'));
    assert(contains(orderLog,'ORDER_OK sections=12'))
    disp('ORDER_OK sections=12')
    switchLog = run_lab(fullfile(root,'03_logic','examples','check_switch.m'));
    assert(contains(switchLog,'SWITCH_OK sections=12'))
    disp('SWITCH_OK sections=12')
    chapter3Log = run_lab(fullfile(root,'03_logic','examples','check_chapter3.m'));
    assert(contains(chapter3Log,'CHAPTER3_OK sections=12'))
    disp('CHAPTER3_OK sections=12')
    formulaLog = run_lab(fullfile(root,'04_math','examples','check_formula.m'));
    assert(contains(formulaLog,'FORMULA_OK sections=10'))
    disp('FORMULA_OK sections=10')
    rootsLog = run_lab(fullfile(root,'04_math','examples','check_roots.m'));
    assert(contains(rootsLog,'ROOTS_OK sections=14'))
    disp('ROOTS_OK sections=14')
    trigLog = run_lab(fullfile(root,'04_math','examples','check_trig.m'));
    assert(contains(trigLog,'TRIG_OK sections=13'))
    disp('TRIG_OK sections=13')
    complexLog = run_lab(fullfile(root,'04_math','examples','check_complex.m'));
    assert(contains(complexLog,'COMPLEX_OK sections=13'))
    disp('COMPLEX_OK sections=13')
    elementLog = run_lab(fullfile(root,'04_math','examples','check_element.m'));
    assert(contains(elementLog,'ELEMENT_OK sections=13'))
    disp('ELEMENT_OK sections=13')
    resultLog = run_lab(fullfile(root,'04_math','examples','check_result.m'));
    assert(contains(resultLog,'RESULT_OK sections=13'))
    disp('RESULT_OK sections=13')
    roundingLog = run_lab(fullfile(root,'04_math','examples','check_rounding.m'));
    assert(contains(roundingLog,'ROUNDING_OK sections=13'))
    disp('ROUNDING_OK sections=13')
    rcLog = run_lab(fullfile(root,'04_math','examples','check_rc_response.m'));
    assert(contains(rcLog,'RC_RESPONSE_OK sections=13'))
    disp('RC_RESPONSE_OK sections=13')
    mathLog = run_lab(fullfile(root,'04_math','examples','check_math_review.m'));
    assert(contains(mathLog,'MATH_SEQUENCE_OK scripts=9 sections=114'))
    assert(contains(mathLog,'MATH_REVIEW_OK sections=12'))
    disp('MATH_SEQUENCE_OK scripts=9 sections=114')
    disp('MATH_REVIEW_OK sections=12')
    buildLog = run_lab(fullfile(root,'05_arrays','examples','check_build_arrays.m'));
    assert(contains(buildLog,'BUILD_ARRAYS_OK sections=15'))
    disp('BUILD_ARRAYS_OK sections=15')
    indexingLog = run_lab(fullfile(root,'05_arrays','examples','check_index_arrays.m'));
    assert(contains(indexingLog,'INDEX_ARRAYS_OK sections=18'))
    disp('INDEX_ARRAYS_OK sections=18')
    maskLog = run_lab(fullfile(root,'05_arrays','examples','check_mask_arrays.m'));
    assert(contains(maskLog,'MASK_ARRAYS_OK sections=22'))
    disp('MASK_ARRAYS_OK sections=22')
    arrangeLog = run_lab(fullfile(root,'05_arrays','examples','check_arrange_arrays.m'));
    assert(contains(arrangeLog,'ARRANGE_ARRAYS_OK sections=18'))
    disp('ARRANGE_ARRAYS_OK sections=18')
    computeLog = run_lab(fullfile(root,'05_arrays','examples','check_compute_arrays.m'));
    assert(contains(computeLog,'COMPUTE_ARRAYS_OK sections=18'))
    disp('COMPUTE_ARRAYS_OK sections=18')
    summaryLog = run_lab(fullfile(root,'05_arrays','examples','check_summary_arrays.m'));
    assert(contains(summaryLog,'SUMMARY_ARRAYS_OK sections=20'))
    disp('SUMMARY_ARRAYS_OK sections=20')
    recordLog = run_lab(fullfile(root,'05_arrays','examples','check_record_arrays.m'));
    assert(contains(recordLog,'RECORD_ARRAYS_OK sections=24'))
    disp('RECORD_ARRAYS_OK sections=24')
    arrayReviewLog = run_lab(fullfile(root,'05_arrays','examples','check_array_review.m'));
    assert(contains(arrayReviewLog,'ARRAY_SEQUENCE_OK scripts=8 sections=147'))
    assert(contains(arrayReviewLog,'ARRAY_REVIEW_OK sections=12'))
    disp('ARRAY_SEQUENCE_OK scripts=8 sections=147')
    disp('ARRAY_REVIEW_OK sections=12')
    forLog = run_lab(fullfile(root,'06_loops','examples','check_for_loops.m'));
    assert(contains(forLog,'FOR_LOOPS_OK sections=22'))
    disp('FOR_LOOPS_OK sections=22')
    whileLog = run_lab(fullfile(root,'06_loops','examples','check_while_loops.m'));
    assert(contains(whileLog,'WHILE_LOOPS_OK sections=24'))
    disp('WHILE_LOOPS_OK sections=24')
    compareLog = run_lab(fullfile(root,'06_loops','examples','check_compare_loops.m'));
    assert(contains(compareLog,'COMPARE_LOOPS_OK sections=24'))
    disp('COMPARE_LOOPS_OK sections=24')
    nestedLog = run_lab(fullfile(root,'06_loops','examples','check_nested_loops.m'));
    assert(contains(nestedLog,'NESTED_LOOPS_OK sections=24'))
    disp('NESTED_LOOPS_OK sections=24')
    jumpLog = run_lab(fullfile(root,'06_loops','examples','check_jump_loops.m'));
    assert(contains(jumpLog,'JUMP_LOOPS_OK sections=25'))
    disp('JUMP_LOOPS_OK sections=25')
    stateLog = run_lab(fullfile(root,'06_loops','examples','check_state_loops.m'));
    assert(contains(stateLog,'STATE_LOOPS_OK sections=25'))
    disp('STATE_LOOPS_OK sections=25')
    loopReviewLog = run_lab(fullfile(root,'06_loops','examples','check_loop_review.m'));
    assert(contains(loopReviewLog,'LOOP_SEQUENCE_OK scripts=7 sections=162'))
    assert(contains(loopReviewLog,'LOOP_REVIEW_OK sections=18'))
    disp('LOOP_SEQUENCE_OK scripts=7 sections=162')
    disp('LOOP_REVIEW_OK sections=18')
    callLog = run_lab(fullfile(root,'07_functions','examples','check_function_calls.m'));
    assert(contains(callLog,'FUNCTION_CALLS_OK sections=27'))
    disp('FUNCTION_CALLS_OK sections=27')
    argumentLog = run_lab(fullfile(root,'07_functions','examples','check_argument_calls.m'));
    assert(contains(argumentLog,'ARGUMENT_CALLS_OK sections=36'))
    disp('ARGUMENT_CALLS_OK sections=36')
    scopeLog = run_lab(fullfile(root,'07_functions','examples','check_scope_calls.m'));
    assert(contains(scopeLog,'SCOPE_CALLS_OK sections=33'))
    disp('SCOPE_CALLS_OK sections=33')
    handleLog = run_lab(fullfile(root,'07_functions','examples','check_handle_calls.m'));
    assert(contains(handleLog,'HANDLE_CALLS_OK sections=38'))
    disp('HANDLE_CALLS_OK sections=38')
    passLog = run_lab(fullfile(root,'07_functions','examples','check_pass_calls.m'));
    assert(contains(passLog,'PASS_CALLS_OK sections=31'))
    disp('PASS_CALLS_OK sections=31')
    debugLog = run_lab(fullfile(root,'07_functions','examples','check_debug.m'));
    assert(contains(debugLog,'DEBUG_OK records=15'))
    disp('DEBUG_OK records=15')
    guardLog = run_lab(fullfile(root,'07_functions','examples','check_guard_calls.m'));
    assert(contains(guardLog,'GUARD_CALLS_OK sections=32'))
    disp('GUARD_CALLS_OK sections=32')
    reviewFunctionLog = run_lab(fullfile(root,'07_functions','examples','check_function_review.m'));
    assert(contains(reviewFunctionLog,'FUNCTION_REVIEW_OK sections=22'))
    disp('FUNCTION_REVIEW_OK sections=22')
    sequenceLog = run_lab(fullfile(root,'07_functions','examples','check_function_sequence.m'));
    assert(contains(sequenceLog,'FUNCTION_SEQUENCE_OK scripts=7 sections=219'))
    disp('FUNCTION_SEQUENCE_OK scripts=7 sections=219')
    frameLog = run_lab(fullfile(labs,'variables','examples','test_flags.m'));
    assert(contains(frameLog,'LOGIC27_OK'))
    layoutLog = run_lab(fullfile(labs,'arrays','examples','check_layout.m'));
    assert(contains(layoutLog,'LAYOUT44_OK'))
    operatorLog = run_lab(fullfile(labs,'arrays','examples','check_operators.m'));
    assert(contains(operatorLog,'OPERATORS45_OK'))
    statsLog = run_lab(fullfile(labs,'arrays','examples','check_stats.m'));
    assert(contains(statsLog,'STATS46_OK'))
    endLog = run_lab(fullfile(labs,'arrays','examples','check_chapter4.m'));
    assert(contains(endLog,'CHAPTER4_OK'))
    reviewLog = evalc('review_logic');
    assert(~contains([valuesLog relationsLog truthLog evaluationLog groupingLog reductionLog ...
            choiceLog orderLog switchLog chapter3Log formulaLog rootsLog trigLog complexLog elementLog ...
            resultLog roundingLog rcLog mathLog buildLog indexingLog maskLog arrangeLog computeLog summaryLog ...
            recordLog arrayReviewLog forLog whileLog compareLog nestedLog jumpLog stateLog loopReviewLog callLog argumentLog scopeLog handleLog ...
            frameLog layoutLog operatorLog statsLog endLog reviewLog], ...
        {fileparts(root),tempdir},'IgnoreCase',true))
    disp('LOGIC27_OK')
    disp('LAYOUT44_OK')
    disp('OPERATORS45_OK')
    disp('STATS46_OK')
    disp('CHAPTER4_OK')
    % 把已完成的图形课与第一版的绘图复习实验分开核对。
    cd(fullfile(root,'08_graphics','examples'))
    objectsLog = check_objects81();
    objectsFile = fullfile(root,'08_graphics','assets','objects81.txt');
    plotLog = check_plot82();
    plotFile = fullfile(root,'08_graphics','assets','plot82.txt');
    layersLog = check_layers83();
    layersFile = fullfile(root,'08_graphics','assets','layers83.txt');
    samplesLog = check_samples84();
    samplesFile = fullfile(root,'08_graphics','assets','samples84.txt');
    gridsLog = check_grids85();
    gridsFile = fullfile(root,'08_graphics','assets','grids85.txt');
    reviewLog8 = check_review87();
    reviewFile8 = fullfile(root,'08_graphics','assets','review87.txt');
    deliveryLog = check_delivery8();
    deliveryFile = fullfile(root,'08_graphics','assets','delivery8.txt');
    labelsLog = check_labels86();
    labelsFile = fullfile(root,'08_graphics','assets','labels86.txt');
    cd(fullfile(root,'09_data','examples'))
    [~,~,matRecordLog] = check_records91();
    [~,~,tableIndexLog] = check_tables92();
    [~,~,timingLog] = check_timing94();
    [~,~,missingLog] = check_missing95();
    [~,~,exportsLog] = check_exports96();
    [~,~,dataReviewLog] = check_review97();
    [~,~,importLog] = check_imports93();
    timingFile = fullfile(root,'09_data','assets','timing94.txt');
    missingFile = fullfile(root,'09_data','assets','missing95.txt');
    exportsFile = fullfile(root,'09_data','assets','exports96.txt');
    dataReviewFile = fullfile(root,'09_data','assets','review97.txt');
    cd(fullfile(root,'M_alarm','examples'))
    [~,~,alarmLog] = check_alarm_steps();
    check_alarm_cases
    alarmFile = fullfile(root,'M_alarm','assets','alarm_steps.txt');
    cd(fullfile(root,'09_data','examples'))
    importFile = fullfile(root,'09_data','assets','imports93.txt');
    tableIndexFile = fullfile(root,'09_data','assets','tables92.txt');
    recordFile = fullfile(root,'09_data','assets','records91.txt');
    if mode == "check"
        published = fileread(timingFile,'Encoding','UTF-8');
        assert(strcmp(strrep(published,sprintf('\r\n'),newline),timingLog), ...
            '9.4 的回显与随书日志不一致。')
        published = fileread(missingFile,'Encoding','UTF-8');
        assert(strcmp(strrep(published,sprintf('\r\n'),newline),missingLog), ...
            '9.5 的回显与随书日志不一致。')
        published = fileread(exportsFile,'Encoding','UTF-8');
        assert(strcmp(strrep(published,sprintf('\r\n'),newline),exportsLog), ...
            '9.6 的回显与随书日志不一致。')
        published = fileread(dataReviewFile,'Encoding','UTF-8');
        assert(strcmp(strrep(published,sprintf('\r\n'),newline),dataReviewLog), ...
            '第 9 章章末回显与随书日志不一致。')
        published = fileread(alarmFile,'Encoding','UTF-8');
        assert(strcmp(strrep(published,sprintf('\r\n'),newline),alarmLog), ...
            '综合实验 M 的回显与随书日志不一致。')
        published = fileread(importFile,'Encoding','UTF-8');
        assert(strcmp(strrep(published,sprintf('\r\n'),newline),importLog), ...
            '9.3 的回显与随书日志不一致。')
        published = fileread(tableIndexFile,'Encoding','UTF-8');
        assert(strcmp(strrep(published,sprintf('\r\n'),newline),tableIndexLog), ...
            '9.2 的回显与随书日志不一致。')
        published = fileread(recordFile,'Encoding','UTF-8');
        assert(strcmp(strrep(published,sprintf('\r\n'),newline),matRecordLog), ...
            '9.1 的回显与随书日志不一致。')
        published = fileread(objectsFile,'Encoding','UTF-8');
        assert(strcmp(strrep(published,sprintf('\r\n'),newline),objectsLog), ...
            '8.1 的回显与随书日志不一致。')
        published = fileread(plotFile,'Encoding','UTF-8');
        assert(strcmp(strrep(published,sprintf('\r\n'),newline),plotLog), ...
            '8.2 的回显与随书日志不一致。')
        published = fileread(layersFile,'Encoding','UTF-8');
        assert(strcmp(strrep(published,sprintf('\r\n'),newline),layersLog), ...
            '8.3 的回显与随书日志不一致。')
        published = fileread(samplesFile,'Encoding','UTF-8');
        assert(strcmp(strrep(published,sprintf('\r\n'),newline),samplesLog), ...
            '8.4 的回显与随书日志不一致。')
        published = fileread(gridsFile,'Encoding','UTF-8');
        assert(strcmp(strrep(published,sprintf('\r\n'),newline),gridsLog), ...
            '8.5 的回显与随书日志不一致。')
        published = fileread(reviewFile8,'Encoding','UTF-8');
        assert(strcmp(strrep(published,sprintf('\r\n'),newline),reviewLog8), ...
            '第 8 章末清单与随书日志不一致。')
        published = fileread(deliveryFile,'Encoding','UTF-8');
        assert(strcmp(strrep(published,sprintf('\r\n'),newline),deliveryLog), ...
            '第 8 章读图与双图导出的回显与随书日志不一致。')
        published = fileread(labelsFile,'Encoding','UTF-8');
        assert(strcmp(strrep(published,sprintf('\r\n'),newline),labelsLog), ...
            '8.6 的回显与随书日志不一致。')
    end
    writtenCount = 0;
    if mode == "write-logs"
        write_log(recordFile,matRecordLog)
        write_log(tableIndexFile,tableIndexLog)
        write_log(timingFile,timingLog)
        write_log(missingFile,missingLog)
        write_log(exportsFile,exportsLog)
        write_log(dataReviewFile,dataReviewLog)
        write_log(alarmFile,alarmLog)
        write_log(importFile,importLog)
        write_log(objectsFile,objectsLog)
        write_log(plotFile,plotLog)
        write_log(layersFile,layersLog)
        write_log(samplesFile,samplesLog)
        write_log(gridsFile,gridsLog)
        write_log(labelsFile,labelsLog)
        write_log(reviewFile8,reviewLog8)
        write_log(deliveryFile,deliveryLog)
        write_log(fullfile(root,'02_basics','assets','values_log.txt'), ...
            clean_log('第 2 章　变量、表达式与数据类型',valuesLog))
        write_log(fullfile(root,'03_logic','assets','relations_log.txt'), ...
            clean_log('3.1　关系运算符与逻辑值',relationsLog))
        write_log(fullfile(root,'03_logic','assets','truth_log.txt'), ...
            clean_log('3.2　逻辑运算与真值表',truthLog))
        write_log(fullfile(root,'03_logic','assets','evaluation_log.txt'), ...
            clean_log('3.3　逐元素逻辑与短路求值',evaluationLog))
        write_log(fullfile(root,'03_logic','assets','grouping_log.txt'), ...
            clean_log('3.4　组合条件与运算优先级',groupingLog))
        write_log(fullfile(root,'03_logic','assets','reduction_log.txt'), ...
            clean_log('3.5　逐项判断与整组判断',reductionLog))
        write_log(fullfile(root,'03_logic','assets','choice_log.txt'), ...
            clean_log('3.6　if 语句',choiceLog))
        write_log(fullfile(root,'03_logic','assets','order_log.txt'), ...
            clean_log('3.7　分支顺序与嵌套',orderLog))
        write_log(fullfile(root,'03_logic','assets','switch_log.txt'), ...
            clean_log('3.8　switch 语句',switchLog))
        write_log(fullfile(root,'03_logic','assets','chapter3_log.txt'), ...
            clean_log('第 3 章　章末复习与编程练习',chapter3Log))
        write_log(fullfile(root,'04_math','assets','formula_log.txt'), ...
            clean_log('4.1　公式转写',formulaLog))
        write_log(fullfile(root,'04_math','assets','roots_log.txt'), ...
            clean_log('4.2　根式、指数与对数',rootsLog))
        write_log(fullfile(root,'04_math','assets','trig_log.txt'), ...
            clean_log('4.3　三角函数与方向角',trigLog))
        write_log(fullfile(root,'04_math','assets','complex_log.txt'), ...
            clean_log('4.4　复数与相角',complexLog))
        write_log(fullfile(root,'04_math','assets','element_log.txt'), ...
            clean_log('4.5　逐元素运算',elementLog))
        write_log(fullfile(root,'04_math','assets','result_log.txt'), ...
            clean_log('4.6　结果检查',resultLog))
        write_log(fullfile(root,'04_math','assets','rounding_log.txt'), ...
            clean_log('4.7　取整与余数',roundingLog))
        write_log(fullfile(root,'04_math','assets','rc_response_log.txt'), ...
            clean_log('4.8　综合计算',rcLog))
        write_log(fullfile(root,'04_math','assets','math_review_log.txt'), ...
            clean_log('第 4 章　章末复习与编程练习',mathLog))
        write_log(fullfile(root,'05_arrays','assets','build_arrays_log.txt'), ...
            clean_log('5.1　构造与预分配',buildLog))
        write_log(fullfile(root,'05_arrays','assets','index_arrays_log.txt'), ...
            clean_log('5.2　位置下标、线性下标与赋值',indexingLog))
        write_log(fullfile(root,'05_arrays','assets','mask_arrays_log.txt'), ...
            clean_log('5.3　逻辑索引与原位置',maskLog))
        write_log(fullfile(root,'05_arrays','assets','arrange_arrays_log.txt'), ...
            clean_log('5.4　拼接、转置与重排',arrangeLog))
        write_log(fullfile(root,'05_arrays','assets','compute_arrays_log.txt'), ...
            clean_log('5.5　兼容尺寸、隐式扩展与矩阵乘除幂',computeLog))
        write_log(fullfile(root,'05_arrays','assets','summary_arrays_log.txt'), ...
            clean_log('5.6　按维统计、峰值与原帧回查',summaryLog))
        write_log(fullfile(root,'05_arrays','assets','record_arrays_log.txt'), ...
            clean_log('5.7　元胞数组和结构体',recordLog))
        write_log(fullfile(root,'05_arrays','assets','array_review_log.txt'), ...
            clean_log('第 5 章　章末复习与编程练习',arrayReviewLog))
        write_log(fullfile(root,'06_loops','assets','for_loops_log.txt'), ...
            clean_log('6.1　for 语句',forLog))
        write_log(fullfile(root,'06_loops','assets','while_loops_log.txt'), ...
            clean_log('6.2　while 语句',whileLog))
        write_log(fullfile(root,'06_loops','assets','compare_loops_log.txt'), ...
            clean_log('6.3　两种循环的选择与改写',compareLog))
        write_log(fullfile(root,'06_loops','assets','nested_loops_log.txt'), ...
            clean_log('6.4　嵌套循环',nestedLog))
        write_log(fullfile(root,'06_loops','assets','jump_loops_log.txt'), ...
            clean_log('6.5　break 与 continue',jumpLog))
        write_log(fullfile(root,'06_loops','assets','state_loops_log.txt'), ...
            clean_log('6.6　循环中的状态',stateLog))
        write_log(fullfile(root,'06_loops','assets','loop_review_log.txt'), ...
            clean_log('第 6 章　章末复习与编程练习',loopReviewLog))
        write_log(fullfile(root,'07_functions','assets','function_calls_log.txt'), ...
            clean_log('7.1　函数定义行、函数文件与调用',callLog))
        write_log(fullfile(root,'07_functions','assets','argument_calls_log.txt'), ...
            clean_log('7.2　形参与实参、输出列表与提前返回',argumentLog))
        write_log(fullfile(root,'07_functions','assets','scope_calls_log.txt'), ...
            clean_log('7.3　工作区与可见范围',scopeLog))
        write_log(fullfile(root,'07_functions','assets','handle_calls_log.txt'), ...
            clean_log('7.4　函数句柄与匿名函数',handleLog))
        write_log(fullfile(root,'07_functions','assets','pass_calls_log.txt'), ...
            clean_log('7.5　把函数作为输入',passLog))
        write_log(fullfile(root,'07_functions','assets','debug_log.txt'), ...
            clean_log('7.6　断点、单步和调用栈',debugLog))
        write_log(fullfile(root,'07_functions','assets','guard_calls_log.txt'), ...
            clean_log('7.7　输入检查与最小复现',guardLog))
        write_log(fullfile(root,'07_functions','assets','function_review_log.txt'), ...
            clean_log('第 7 章　复习与编程练习',reviewFunctionLog))
        write_log(fullfile(labs,'variables','assets','frame_flags.txt'), ...
            clean_log('2.7　逐项逻辑与整组判断',frameLog))
        write_log(fullfile(labs,'arrays','assets','layout_log.txt'), ...
            clean_log('4.4　拼接与重排',layoutLog))
        write_log(fullfile(labs,'arrays','assets','operators_log.txt'), ...
            clean_log('4.5　兼容尺寸与矩阵运算',operatorLog))
        write_log(fullfile(labs,'arrays','assets','stats_log.txt'), ...
            clean_log('4.6　按维统计',statsLog))
        write_log(fullfile(labs,'arrays','assets','chapter4_log.txt'), ...
            clean_log('第 4 章　章末小结与练习',endLog))
        write_log(fullfile(fileparts(root),'review','logic_cases','run_log.txt'), ...
            clean_log('复习　报警、逐项判断与短路求值',reviewLog))
        for k = 1:numel(logs)
            folder = fullfile(cases{k,1},'assets');
            if ~isfolder(folder)
                mkdir(folder)
            end
            filename = fullfile(folder,cases{k,2});
            write_log(filename,logs{k})
        end
        for k = 1:8
            filename = fullfile(cases{k+1,1},'examples',sprintf('p%02d_lab.txt',k));
            write_log(filename,labLogs{k})
        end
        write_log(fullfile(root,'00_intro','assets','first_reading.txt'),firstLog)
        fprintf('MATLAB_LOGS_WRITTEN count=%d\n',writtenCount)
    end
    disp('MATLAB_PART1_OK chapters=9 handoff=1')

    function write_log(target,contents)
        % 只统计本次成功写入的日志，新增清单不需要手改总数。
        write_utf8_log(target,contents)
        writtenCount = writtenCount + 1;
    end
end

function text = clean_log(title,body)
    body = regexprep(body,'<a href="matlab:[^>]*>|</a>','');
    body = regexprep(body,'[ \t\r]+\n','\n');
    text = sprintf('%s\nMATLAB R%s (%s)\n\n%s\n', ...
        title,version('-release'),computer('arch'),strtrim(body));
end

function result = run_lab(script)
    format short
    format compact
    result = evalc('run(script)');
    if exist('F','var') && isgraphics(F,'figure')
        close(F)
    end
end

function log = first_reading_check(root)
    cd(fullfile(root,'00_intro','examples'))
    format compact
    format short
    % 同时核对旧值和复算后的值。只查脚本结束时的工作区会漏掉查询步骤。
    body = evalc('first_reading');
    trace = regexprep(strtrim(body),'\s+',' ');
    expected = ['ans = 60 temp = 80 room = 20 delta = 60 temp = 50 ' ...
                'delta = 60 delta = 30 ans = -30'];
    assert(strcmp(trace,expected),'请核对温差计算的逐行回显和减法方向')
    assert(~contains(body,{fileparts(root),tempdir},'IgnoreCase',true))
    log = sprintf('MATLAB R%s (%s)\n>> first_reading\n%s', ...
        version('-release'),computer('arch'),body);

    % 检查只改室温、负温差、输入相等和电压偏差这几种变式。
    answers = evalc('opening_exercises');
    log = regexprep([log newline answers],'[ \t\r]+\n','\n');
end

function opening_exercises
    script_storage_check
    disp('【辨错　外壳温度改为 56，单位 °C】')
    temp = 56
    room = 20
    temp - room
    assert(ans==36)
    80 - temp
    assert(ans==24)
    disp('【复习题　查询与重算，单位 °C】')
    temp = 18
    room = 23
    delta = temp - room
    room = 21
    delta
    assert(delta==-5)
    delta = temp - room
    assert(delta==-3)
    disp('【练习一　相等的输入与不相等的输入，单位 °C】')
    temp = 24
    room = 24
    temp - room
    assert(ans==0)
    room - temp
    assert(ans==0)
    temp = 27
    temp - room
    assert(ans==3)
    room - temp
    assert(ans==-3)
    disp('【练习二　实测值减标称值，教学数据，单位 mV】')
    measured = 3275
    nominal = 3300
    offset = measured - nominal
    assert(offset==-25)
    measured = 3310
    offset
    assert(offset==-25)
    offset = measured - nominal
    assert(offset==10)
end

function script_storage_check
    % 让文件写入与运行分开。两个函数工作区分别代表原有结果和空白起点。
    disp('【保存与执行　批处理写入脚本，再用独立工作区读取、运行】')
    file = [tempname '.m'];
    disp('>> 80 - 20')
    80 - 20
    assert(ans==60)
    writelines("50 - 20",file)
    cleanup = onCleanup(@() delete(file)); %#ok<NASGU>
    assert(ans==60)
    fprintf('保存脚本后，原工作区的 ans = %d\n',ans)
    read_then_run(file)
end

function read_then_run(file)
    assert(~exist('ans','var'))
    line = strtrim(fileread(file));
    assert(strcmp(line,'50 - 20') && ~exist('ans','var'))
    fprintf('新工作区只读到脚本文字 %s，尚无 ans\n',line)
    disp('运行这份脚本')
    run(file)
    assert(ans==30)
end

function cooling_check(root)
    cd(fullfile(root,'00_intro','examples'))
    disp('【先算一个温差，再把同一个室温从两次读数中减去】')
    disp('>> 80 - 20')
    80 - 20
    assert(ans==60)
    disp('>> excess_C = 80 - 20')
    excess_C = 80 - 20
    assert(excess_C==60)
    disp('>> [80 50] - 20')
    [80 50] - 20
    assert(isequal(ans,[60 30]))
    disp('>> 30/60, 20 + (50 - 20)/2, 50/2')
    30/60
    20 + (50 - 20)/2
    50/2
    assert(30/60==0.5 && 20+(50-20)/2==35 && 50/2==25)
    disp('【用 0、10 分钟的模拟读数定比例，保留后两次检验】')
    disp('>> cooling_demo')
    cooling_demo
    closeFigure = onCleanup(@() close(F)); %#ok<NASGU>
    assert(isequal(results{:,:},[0 80 80 0;10 50 50 0;20 35 35 0;30 29 27.5 1.5]))
    assert(isequal(model.XData,time_min) && isequal(model.YData,predicted_C))
    assert(isequal(seen.XData,time_min) && isequal(seen.YData,observed_C))
    assert(ambient.Value==20 && ratio==0.5)
    assert(~isempty(findobj(ax,'Type','text','String',sprintf('%g °C',observed_C(end)))))
    disp('【温差比与第 30 分钟的偏差，偏差取读数减预测，单位 °C】')
    disp('>> ratio, observed_C(4) - predicted_C(4)')
    ratio
    observed_C(4) - predicted_C(4)
    disp('【若每次都降 30 °C，比较两个模型在四个时刻的预测】')
    disp('>> constant_C = 80 - 30*steps, predicted_C')
    constant_C = 80 - 30*steps
    predicted_C
    assert(isequal(constant_C,[80 50 20 -10]) && constant_C(end)<room_C)
    disp('【只检验后两点，分别以 2 °C 和 1 °C 为允许的最大绝对偏差】')
    disp('>> errors = abs(error_C(3:4)); [all(errors <= 2) all(errors <= 1)]')
    errors = abs(error_C(3:4));
    [all(errors <= 2) all(errors <= 1)]
    assert(all(errors<=2) && ~all(errors<=1))
    disp('【只把第 30 分钟的读数改成 27，比较两个检验点的偏差】')
    disp('>> [35 27] - predicted_C(3:4)')
    [35 27] - predicted_C(3:4)
    assert(isequal(ans,[0 -0.5]) && all(abs(ans)<=1))
    disp('【留点检验与滚动更新，第 20 分钟读数改为 36】')
    disp('>> [36 29]-[35 27.5], [36 29]-[35 20+(36-20)/2]')
    [36 29]-[35 27.5]
    assert(isequal(ans,[1 1.5]))
    [36 29]-[35 20+(36-20)/2]
    assert(isequal(ans,[1 1]))
    disp('【室温 18，初温 58，十分钟 42，末次读数 30】')
    disp('>> r=(42-18)/(58-18), next=18+(42-18)*r, delta=30-next')
    r=(42-18)/(58-18)
    next=18+(42-18)*r
    delta=30-next
    assert(abs(delta+2.4)<1e-12)
    disp('【初温等于室温时，按已知比例预测与用读数反推比例】')
    disp('>> 20 + (20-20)*ratio.^steps, (20-20)/(20-20)')
    20 + (20-20)*ratio.^steps
    (20-20)/(20-20)
    assert(isnan(ans))
end

function desktop_names
    % 保持与命令窗口相同的按名查找方式，保留相对位置，隐去本机路径。
    here = pwd;
    restoreDir = onCleanup(@() cd(here)); %#ok<NASGU>
    prefix = fileparts(fileparts(fileparts(here)));
    disp('【1.3　同一份脚本的两个入口。按钮操作见图 1.3-4，批处理用 run 复算】')
    cd two
    assert(strcmpi(which('count_slots'),fullfile(pwd,'count_slots.m')))
    for k = 1:2
        disp('>> n = 5; y = 2*n')
        n = 5; y = 2*n
        assert(y == 10 && n == 5)
        fprintf('执行前  n = %d, y = %d\n',n,y)
        if k == 1
            disp('>> run(''count_slots.m'')')
            run('count_slots.m')
        else
            disp('>> count_slots')
            fprintf('%s',evalc('count_slots'))
        end
        assert(n == 4 && y == 8)
        fprintf('执行后  n = %d, y = %d\n',n,y)
    end

    % 每组都显式恢复相同的 n 和 y，避免继承上一组刚算出的结果。
    disp('【1.3　只算乘法、手输两句和按名运行。先试五次，再试七次】')
    for sampled = [5 7]
        fprintf('>> n = %d; y = 8;\n',sampled)
        n = sampled; y = 8;
        fprintf('起点    n = %d, y = %d\n',n,y)
        disp('>> y = 2*n')
        y = 2*n
        assert(n == sampled && y == 2*sampled)
        fprintf('只乘    n = %d, y = %d\n',n,y)

        fprintf('>> n = %d; y = 8;\n',sampled)
        n = sampled; y = 8;
        fprintf('起点    n = %d, y = %d\n',n,y)
        disp('>> n = 4;')
        n = 4;
        assert(n == 4 && y == 8)
        fprintf('赋值后  n = %d, y = %d\n',n,y)
        disp('>> y = 2*n')
        y = 2*n
        assert(n == 4 && y == 8)
        fprintf('两句后  n = %d, y = %d\n',n,y)

        fprintf('>> n = %d; y = 8;\n',sampled)
        n = sampled; y = 8;
        assert(n == sampled && y == 8)
        fprintf('起点    n = %d, y = %d\n',n,y)
        disp('>> count_slots')
        echoText = evalc('count_slots');
        fprintf('%s',echoText)
        assert(n == 4 && y == 8 && ~isempty(regexp(echoText,'y\s*=\s*8\s*$','once')))
        fprintf('脚本后  n = %d, y = %d\n',n,y)
    end
    disp('【1.3　依次进入 two、上一级、three、two】')
    for folder = {'two','','three','two'}
        cd(fullfile(here,folder{1}))
        disp('>> pwd')
        fprintf('%s',strrep(evalc('pwd'),prefix,'…'))
        disp('>> which count_slots')
        fprintf('%s',strrep(evalc('which count_slots'),prefix,'…'))
        disp('>> which count_slots -all')
        fprintf('%s',strrep(evalc('which count_slots -all'),prefix,'…'))
        disp('>> count_slots')
        if isempty(folder{1})
            assert(isempty(which('count_slots')))
            try
                evalc('count_slots');
                error('desktop:UnexpectedScript','上一级不应找到子目录的脚本')
            catch E
                assert(strcmp(E.identifier,'MATLAB:UndefinedFunction'))
                disp(E.identifier)
            end
            disp('>> y')
            y
            assert(y == 8)
        else
            assert(strcmpi(which('count_slots'),fullfile(pwd,'count_slots.m')))
            fprintf('%s',evalc('count_slots'))
            assert(n == 4 && y == 8 + 4*strcmp(folder{1},'three'))
        end
    end
    disp('【1.3　同名变量与脚本】')
    disp('>> count_slots = 99;')
    % 在运行时引入变量，避免函数解析阶段把此前的脚本名也认作局部变量。
    eval('count_slots = 99;')
    disp('>> which count_slots')
    which count_slots
    disp('>> which count_slots -all')
    fprintf('%s',strrep(evalc('which count_slots -all'),prefix,'…'))
    disp('>> count_slots')
    fprintf('%s',evalc('count_slots'))
    assert(eval('count_slots') == 99 && y == 8)
    disp('>> clear count_slots')
    clear count_slots
    disp('>> which count_slots')
    fprintf('%s',strrep(evalc('which count_slots'),prefix,'…'))
    assert(strcmpi(which('count_slots'),fullfile(pwd,'count_slots.m')))
    disp('>> count_slots')
    fprintf('%s',evalc('count_slots'))
    assert(n == 4 && y == 8)
    disp('【1.3　读程序练习：两种记录方案】')
    cd(fullfile(here,'three'))
    disp('>> n = 6; y = 2*n')
    n = 6; y = 2*n
    fprintf('试算后 n = %d, y = %d\n',n,y)
    assert(n == 6 && y == 12)
    disp('指定文件 three/count_slots.m（批处理用 run 复算）')
    run('count_slots.m')
    fprintf('运行后 n = %d, y = %d\n',n,y)
    assert(n == 4 && y == 12)
    disp('>> n = 7;')
    n = 7;
    fprintf('单独赋值后 n = %d, y = %d\n',n,y)
    assert(n == 7 && y == 12)
    disp('>> count_slots')
    fprintf('%s',evalc('count_slots'))
    fprintf('按名运行后 n = %d, y = %d\n',n,y)
    assert(n == 4 && y == 12)
end

function desktop_check(root)
    cd(fullfile(root,'01_desktop','examples'))
    % 保留脚本中的变量查找行为。函数内直接访问已清除的局部变量会报另一种错误。
    command_history
    assert(base == 5 && n == 4 && y == 8)
    disp('【1.2　练习：两次从 3 出发】')
    disp('>> 1 + 2')
    1 + 2
    disp('>> base = ans;')
    base = ans;
    disp('>> base + 1')
    base + 1
    assert(ans == 4 && base == 3)
    disp('>> base + 1')
    base + 1
    assert(ans == 4 && base == 3)
    disp('【1.2　练习：每次保存三个数】')
    disp('>> n = 4;')
    n = 4;
    disp('>> y = 3*n')
    y = 3*n
    disp('>> n = 6;')
    n = 6;
    disp('>> y')
    y
    assert(n == 6 && y == 12)
    disp('>> y = 3*n')
    y = 3*n
    assert(n == 6 && y == 18)
    disp('【复习区　温差减半与温度减半】')
    disp('>> 20 + (80 - 20)/2')
    20 + (80 - 20)/2
    assert(ans == 50)
    disp('>> 80/2')
    80/2
    assert(ans == 40)
    desktop_names
    desktop_scripts
    desktop_help
end

function desktop_scripts
    % 用文件中的原语句复算。保存、重开和按钮操作另在桌面验证。
    disp('【1.4　从四行脚本生成五条模拟记录】')
    disp('>> sample_log')
    sample_log
    assert(isequal(D,[0 1; 1 3; 2 -1; 3 5; 5 7]) && isequal(last,[5 7]))
    disp('>> [0 1]')
    [0 1]
    disp('>> [0; 1]')
    [0; 1]
    disp('>> t')
    t
    disp('>> c')
    c
    assert(isequal(size(t),[5 1]) && isequal(size(c),[5 1]))
    disp('【1.4　取一个数、一行和最后一个元素】')
    disp('>> D(3,2)')
    D(3,2)
    disp('>> D(3,:)')
    D(3,:)
    disp('>> D(5,:)')
    D(5,:)
    disp('>> D(end,:)')
    D(end,:)
    disp('>> D(end,end)')
    D(end,end)
    disp('>> D(6)')
    D(6)
    disp('>> D(end)')
    D(end)
    assert(D(3,2) == -1 && isequal(D(3,:),[2 -1]) && isequal(D(5,:),last))
    assert(D(end,end) == 7 && D(6) == 1 && D(end) == 7)
    disp('【1.4　短一行与交换两列】')
    disp('>> short_c = [1; 3; -1; 5];')
    short_c = [1; 3; -1; 5];
    disp('>> [t short_c]')
    try
        [t short_c]
        error('desktop:ExpectedSizeMismatch','不同长度的两列不应拼接成功')
    catch E
        disp(E.identifier)
        disp(E.message)
        assert(strcmp(E.identifier,'MATLAB:catenate:dimensionMismatch'))
    end
    disp('>> swapped = [c t]')
    swapped = [c t]
    disp('>> swapped(3,:)')
    swapped(3,:)
    assert(isequal(swapped(3,:),[-1 2]))
    disp('【1.4　末码从 7 改为 9，再恢复原稿】')
    % 在内存中复算两个版本，避免写入读者的文件。
    original = fileread('sample_log.m');
    changed = strrep(original,'-1; 5; 7]','-1; 5; 9]');
    assert(~strcmp(original,changed))
    disp('>> last')
    last
    assert(isequal(last,[5 7]))
    disp('仅准备改稿，尚未执行。批处理在内存中比较版本，保存与重开见图 1.4-8、1.4-9。')
    disp('>> last')
    last
    assert(c(end) == 7 && D(end,2) == 7 && isequal(last,[5 7]))
    disp('执行末码为 9 的四行语句')
    fprintf('%s',evalc(changed))
    assert(isequal(last,[5 9]))
    disp('>> clear t c D last')
    clear t c D last
    disp('>> sample_log')
    sample_log
    assert(isequal(last,[5 7]))
    disp('【1.4　整份、第二节、再整份】')
    disp('>> double_count')
    double_count
    assert(n == 4 && y == 8)
    disp('>> n = 5;')
    n = 5;
    disp('>> y = 2*n')
    y = 2*n
    assert(y == 10)
    disp('>> double_count')
    double_count
    assert(n == 4 && y == 8)
    disp('【1.4　缺少输入时只执行第二节】')
    disp('>> clear n')
    clear n
    disp('>> y = 2*n')
    try
        y = 2*n;
        error('desktop:MissingError','缺少 n 应停在乘法处')
    catch E
        % 函数工作区清除局部变量时的错误标识可能不同，脚本另由 p01_lab 验证。
        assert(ismember(E.identifier,{'MATLAB:refClearedVar','MATLAB:UndefinedFunction'}))
        disp('本次乘法没有完成')
    end
    disp('>> y')
    y
    assert(y == 8)
    disp('>> double_count')
    double_count
    assert(n == 4 && y == 8)
    disp('【1.4　按第三节、第二节、第三节的顺序复算】')
    disp('>> replay_sections')
    replay_sections
    disp('>> c(end) = 9;')
    c(end) = 9;
    disp('>> c(end)')
    c(end)
    disp('>> last = D(end,:)')
    last = D(end,:)
    assert(c(end) == 9 && isequal(last,[5 7]))
    disp('>> D = [t c]')
    D = [t c]
    disp('>> last')
    last
    assert(isequal(last,[5 7]) && isequal(D(end,:),[5 9]))
    disp('>> last = D(end,:)')
    last = D(end,:)
    assert(isequal(last,[5 9]))
    disp('>> replay_sections')
    replay_sections
    assert(c(end) == 7 && isequal(last,[5 7]))
    disp('【1.4　取末行时缺少 D，检查失败后保留的 last】')
    disp('>> clear D')
    clear D
    disp('>> last = D(end,:)')
    try
        last = D(end,:);
        error('desktop:MissingD','缺少 D 时不能取末行')
    catch E
        assert(strcmp(E.identifier,'MATLAB:refClearedVar'))
        disp(E.identifier)
    end
    disp('>> last')
    last
    assert(~exist('D','var') && isequal(last,[5 7]))
    disp('>> D = [t c]; last = D(end,:)')
    D = [t c]; last = D(end,:)
    assert(isequal(last,[5 7]))
    disp('【1.4　读程序与追加第六条记录】')
    disp('>> a = D(5,:)')
    a = D(5,:)
    disp('>> b = D(end,:)')
    b = D(end,:)
    disp('>> d = D(end)')
    d = D(end)
    assert(isequal(a,b) && isequal(b,[5 7]) && d == 7)
    clear t c D last
    disp('>> append_log')
    append_log
    disp('>> a = D(5,:)')
    a = D(5,:)
    disp('>> b = D(end,:)')
    b = D(end,:)
    disp('>> d = D(end)')
    d = D(end)
    disp('>> D(3,2)')
    D(3,2)
    assert(isequal(D,[0 1; 1 3; 2 -1; 3 5; 5 7; 8 11]))
    assert(isequal(a,[5 7]) && isequal(b,[8 11]) && isequal(last,b) && d == 11)
    disp('【1.4　回到原来的五条记录】')
    disp('>> sample_log')
    sample_log
    disp('>> size(D)')
    size(D)
    assert(isequal(size(D),[5 2]) && isequal(last,[5 7]))
end

function desktop_help
    disp('【1.5　先从五条记录建立输入】')
    disp('>> sample_log')
    sample_log
    assert(isequal(last,[5 7]) && D(3,2) == -1)
    disp('【1.5　从帮助中选取两种调用形式】')
    % 只摘出实际语法，避免把帮助链接中的本机安装路径写入日志。
    for query = {'help size','help(''size'')'}
        fprintf('>> %s\n',query{1})
        page = evalc(query{1});
        whole = regexp(page,'sz\s*=\s*size\(A\)','match','once');
        oneDim = regexp(page,'szdim\s*=\s*size\(A,\s*dim\)','match','once');
        assert(~isempty(whole) && ~isempty(oneDim),'未找到 size 的两条参考语法')
        fprintf('%s\n%s\n',whole,oneDim)
    end
    disp('>> D')
    D
    disp('>> shape = size(D)')
    shape = size(D)
    disp('>> size(shape)')
    size(shape)
    assert(isequal(shape,[5 2]) && isequal(ans,[1 2]))

    disp('【1.5　读变量的值与读名字中的字符】')
    disp('>> check_size')
    check_size
    assert(isequal(byValue,[5 2]) && isequal(ans,[1 1]))
    disp('>> last = D(end,:);')
    last = D(end,:);
    assert(isequal(last,[5 7]))
    disp('>> size(''D'')')
    size('D')
    assert(isequal(ans,[1 1]))
    disp('>> size(''DD'')')
    size('DD')
    assert(isequal(ans,[1 2]))
    disp('>> size(last)')
    size(last)
    assert(isequal(ans,[1 2]))
    disp('>> size last')
    size last
    assert(isequal(ans,[1 4]))

    disp('【1.5　同样的尺寸能证明输入相同吗】')
    disp('>> ab = [4 9];')
    ab = [4 9];
    disp('>> size(ab)')
    size(ab)
    assert(isequal(ans,[1 2]))
    disp('>> size ab')
    size ab
    assert(isequal(ans,[1 2]))
    disp('>> ab = [4; 9];')
    ab = [4; 9];
    disp('>> size(ab)')
    size(ab)
    assert(isequal(ans,[2 1]))
    disp('>> size ab')
    size ab
    assert(isequal(ans,[1 2]))
    disp('>> clear ab')
    clear ab
    disp('>> size ab')
    size ab
    assert(isequal(ans,[1 2]))
    disp('>> size(ab)')
    try
        size(ab)
        error('desktop:MissingError','清除 ab 后不应再读到它的值')
    catch E
        assert(ismember(E.identifier,{'MATLAB:refClearedVar','MATLAB:UndefinedFunction'}))
        disp(E.message)
    end

    disp('【1.5　查行列数与取一行记录】')
    disp('>> sample_log')
    sample_log
    disp('>> shape = size(D)')
    shape = size(D)
    assert(isequal(shape,[5 2]))
    disp('>> nRows = size(D,1)')
    nRows = size(D,1)
    disp('>> nCols = size(D,2)')
    nCols = size(D,2)
    assert(nRows == 5 && nCols == 2)
    disp('>> D(1,:)')
    D(1,:)
    disp('>> D(3,:)')
    D(3,:)
    assert(isequal(D(1,:),[0 1]) && isequal(D(3,:),[2 -1]))
    disp('>> D(:,1)')
    D(:,1)
    assert(isequal(ans,[0;1;2;3;5]))

    disp('【1.5　从原稿重建后按尺寸、末行、第三行抽查】')
    clear t c D last
    disp('>> sample_log')
    sample_log
    disp('>> size(D)')
    size(D)
    assert(isequal(ans,[5 2]))
    disp('>> last')
    last
    disp('>> D(3,:)')
    D(3,:)
    assert(isequal(last,[5 7]) && isequal(ans,[2 -1]))
    disp('【1.5　只改末码，尺寸不变】')
    disp('>> c(end) = 9; D = [t c]; last = D(end,:);')
    c(end) = 9; D = [t c]; last = D(end,:);
    disp('>> size(D)')
    size(D)
    assert(isequal(ans,[5 2]))
    disp('>> last')
    last
    disp('>> D(3,:)')
    D(3,:)
    assert(isequal(last,[5 9]) && isequal(ans,[2 -1]))
    disp('【1.5　恢复末码后只改第三个码，尺寸和末行都不变】')
    disp('>> c(end) = 7; c(3) = 6;')
    c(end) = 7; c(3) = 6;
    disp('>> D = [t c]; last = D(end,:);')
    D = [t c]; last = D(end,:);
    disp('>> size(D)')
    size(D)
    assert(isequal(ans,[5 2]))
    disp('>> last')
    last
    disp('>> D(3,:)')
    D(3,:)
    assert(isequal(last,[5 7]) && isequal(ans,[2 6]))
    disp('【1.5　不退出，移除四个变量后重建原始记录】')
    disp('>> clear t c D last')
    clear t c D last
    assert(~exist('last','var') && ~exist('D','var') && isequal(shape,[5 2]) && nRows == 5)
    disp('批处理保留日志中的文字，省略桌面清屏操作 clc。')
    disp('>> sample_log')
    sample_log
    disp('>> size(D)')
    size(D)
    assert(isequal(ans,[5 2]))
    disp('>> D(3,:)')
    D(3,:)
    assert(isequal(ans,[2 -1]))
    disp('>> last')
    last
    assert(isequal(D,[0 1; 1 3; 2 -1; 3 5; 5 7]) && isequal(last,[5 7]))
end

function assignment_check(root)
    previous = pwd;
    restore = onCleanup(@() cd(previous)); %#ok<NASGU>
    cd(fullfile(root,'variables','examples'))
    disp('【2.1.1　第一次运行电子尺脚本】')
    disp('>> ruler_step')
    ruler_step
    assert(rawCode == 2 && zeroCode == 1 && steps == 1 && offset_mm == 1.5)

    disp('【2.1.2　同一次换算的两种存法】')
    disp('>> steps')
    steps
    disp('>> 1.5*steps')
    1.5*steps
    assert(ans == 1.5)
    disp('>> offset_mm = 1.5*steps;')
    offset_mm = 1.5*steps;
    disp('>> 1 + 2')
    1 + 2
    disp('>> offset_mm')
    offset_mm
    disp('>> ans')
    ans
    assert(offset_mm == 1.5 && ans == 3)

    disp('【2.1.3　右移一格，先只重做末行，再按顺序重算】')
    disp('>> previousCode = rawCode;')
    previousCode = rawCode;
    disp('>> rawCode = rawCode + 1')
    rawCode = rawCode + 1
    disp('>> previousCode')
    previousCode
    disp('>> steps')
    steps
    disp('>> offset_mm = 1.5*steps')
    offset_mm = 1.5*steps
    assert(previousCode == 2 && rawCode == 3 && steps == 1 && offset_mm == 1.5)
    disp('>> steps = rawCode - zeroCode')
    steps = rawCode - zeroCode
    disp('>> offset_mm = 1.5*steps')
    offset_mm = 1.5*steps
    assert(steps == 2 && offset_mm == 3)
    disp('【2.1.3　整份重跑，另存的变量仍在】')
    disp('>> ruler_step')
    ruler_step
    disp('>> rawCode')
    rawCode
    disp('>> steps')
    steps
    disp('>> previousCode')
    previousCode
    assert(rawCode == 2 && steps == 1 && offset_mm == 1.5 && previousCode == 2)

    disp('【2.1.4　没有大写开头的 Steps】')
    disp('>> offset_mm = 1.5*Steps')
    try
        offset_mm = 1.5*Steps
        error('assignment:ExpectedMissingName','本次试验要求 Steps 未定义')
    catch err
        assert(strcmp(err.identifier,'MATLAB:UndefinedFunction'))
        disp(err.message)
    end
    disp('>> offset_mm')
    offset_mm
    assert(offset_mm == 1.5)
    disp('【2.1.4　有同名旧值时再试，再用正确的名字重算】')
    disp('>> Steps = 8;')
    Steps = 8;
    disp('>> offset_mm = 1.5*Steps')
    offset_mm = 1.5*Steps
    disp('>> steps')
    steps
    disp('>> Steps')
    Steps
    assert(offset_mm == 12 && steps == 1 && Steps == 8)
    disp('>> offset_mm = 1.5*steps')
    offset_mm = 1.5*steps
    assert(offset_mm == 1.5)
    disp('>> clear Steps')
    clear Steps

    disp('【2.1.4　检查名字和当前版本的长度上限】')
    disp('>> isvarname(''offset_mm'')')
    isvarname('offset_mm')
    disp('>> isvarname(''2nd'')')
    isvarname('2nd')
    disp('>> isvarname(''offset-mm'')')
    isvarname('offset-mm')
    disp('>> iskeyword(''if'')')
    iskeyword('if')
    disp('>> isvarname(''size'')')
    isvarname('size')
    disp('>> namelengthmax')
    namelengthmax
    assert(isvarname('offset_mm') && ~isvarname('2nd') && ~isvarname('offset-mm'))
    assert(iskeyword('if') && ~isvarname('if') && isvarname('size'))
    assert(isvarname(repmat('a',1,namelengthmax)))
    assert(~isvarname(repmat('a',1,namelengthmax+1)))
end

function scalar_check
    % 本节只比较普通实数标量。每次都先记录读者输入，再由 MATLAB 回显。
    disp('【2.2.1　分步算、直接代入和带括号代入，位移单位 mm】')
    disp('>> rawCode = 2;')
    rawCode = 2;
    disp('>> zeroCode = 1;')
    zeroCode = 1;
    disp('>> steps = rawCode - zeroCode;')
    steps = rawCode - zeroCode;
    disp('>> offset_mm = 1.5*steps')
    offset_mm = 1.5*steps
    disp('>> test_mm = 1.5*rawCode - zeroCode')
    test_mm = 1.5*rawCode - zeroCode
    disp('>> one_mm = 1.5*(rawCode - zeroCode)')
    one_mm = 1.5*(rawCode - zeroCode)
    assert(steps == 1 && offset_mm == 1.5 && test_mm == 2 && one_mm == offset_mm)
    disp('【2.2.2　格距的两种单位、取负和减法】')
    disp('>> pitch_m = 1.5e-3')
    pitch_m = 1.5e-3
    disp('>> pitch_mm = 1e3*pitch_m')
    pitch_mm = 1e3*pitch_m
    disp('>> left_m = -1.5e-3')
    left_m = -1.5e-3
    disp('>> gap_m = 1.5-3')
    gap_m = 1.5-3
    assert(pitch_m == 0.0015 && pitch_mm == 1.5 && left_m == -pitch_m && gap_m == -1.5)
    disp('【2.2.2　普通标量的五种运算】')
    disp('>> a = 5;')
    a = 5;
    disp('>> b = 2;')
    b = 2;
    disp('>> a+b')
    a+b
    assert(ans == 7)
    disp('>> a-b')
    a-b
    assert(ans == 3)
    disp('>> a*b')
    a*b
    assert(ans == 10)
    disp('>> a/b')
    a/b
    assert(ans == 2.5)
    disp('>> a^b')
    a^b
    assert(ans == 25)
    assert(isa(a/b,'double') && isscalar(a))
    disp('【2.2.3　单独执行缺少乘号的式子，再补上乘号】')
    disp('>> x = 2;')
    x = 2;
    disp('>> 3x')
    % 将语法错误隔离在这一行，确保检查程序本身仍能解析。
    try
        eval('3x')
        error('scalar:MissingOperatorExpected','3x 应缺少乘号')
    catch err
        assert(strcmp(err.identifier,'MATLAB:m_missing_operator'))
        disp(err.message)
    end
    disp('>> 3*x')
    3*x
    assert(ans == 6)
    disp('【2.2.3　清单 2.1，按乘积、分子、商核对】')
    disp('>> x = 2;')
    x = 2;
    disp('>> product = 3*x')
    product = 3*x
    disp('>> top = product-3')
    top = product-3
    disp('>> travel = top/2')
    travel = top/2
    assert(product == 6 && top == 3 && travel == 1.5)
    disp('【2.2.3　码 2，漏掉分子括号】')
    disp('>> x = 2;')
    x = 2;
    disp('>> u = (3*x-3)/2')
    u = (3*x-3)/2
    disp('>> trial = 3*x-3/2')
    trial = 3*x-3/2
    assert(u == travel && trial == 4.5)
    disp('【2.2.4　从码 0 移到零位码 1】')
    disp('>> x = 0;')
    x = 0;
    disp('>> u = (3*x-3)/2')
    u = (3*x-3)/2
    disp('>> trial = 3*x-3/2')
    trial = 3*x-3/2
    assert(u == -1.5 && trial == u)
    disp('>> x = 1;')
    x = 1;
    disp('>> u = (3*x-3)/2')
    u = (3*x-3)/2
    disp('>> trial = 3*x-3/2')
    trial = 3*x-3/2
    assert(u == 0 && trial == 1.5)
    disp('【2.2.4　右移两格，码 3】')
    disp('>> x = 3;')
    x = 3;
    disp('>> u = (3*x-3)/2')
    u = (3*x-3)/2
    disp('>> trial = 3*x-3/2')
    trial = 3*x-3/2
    assert(u == 3 && trial == 7.5)
    disp('【2.2.5　乘除同级，加减同级】')
    disp('>> 12/2*3')
    12/2*3
    assert(ans == 18)
    disp('>> 12/(2*3)')
    12/(2*3)
    assert(ans == 2)
    disp('>> 12-2+3')
    12-2+3
    assert(ans == 13)
    disp('>> 12-(2+3)')
    12-(2+3)
    assert(ans == 7)
    disp('【2.2.5　平方的底数】')
    disp('>> a = 5;')
    a = 5;
    disp('>> b = 2;')
    b = 2;
    disp('>> a+b^2')
    a+b^2
    assert(ans == 9)
    disp('>> (a+b)^2')
    (a+b)^2
    assert(ans == 49)
    disp('>> -b^2')
    -b^2
    assert(ans == -4)
    disp('>> (-b)^2')
    (-b)^2
    assert(ans == 4)
    disp('【2.2.5　连幂和负指数】')
    disp('>> 2^3^2')
    2^3^2
    assert(ans == 64)
    disp('>> 2^(3^2)')
    2^(3^2)
    assert(ans == 512)
    disp('>> 2^(-3)')
    2^(-3)
    assert(ans == 0.125)
end

function calls_check(root)
    disp('【2.3.1　左移一格，分别查距离和有向位移，单位 mm】')
    disp('>> x = 0;')
    x = 0;
    disp('>> u = (3*x-3)/2;')
    u = (3*x-3)/2;
    disp('>> distance = abs(u)')
    distance = abs(u)
    disp('>> u')
    u
    assert(distance == 1.5 && u == -1.5)

    disp('【2.3.1　先改码值，再重算位移和距离】')
    disp('>> x = 2;')
    x = 2;
    disp('>> u')
    u
    assert(u == -1.5)
    disp('>> u = (3*x-3)/2')
    u = (3*x-3)/2
    disp('>> distance = abs(u)')
    distance = abs(u)
    assert(u == 1.5 && distance == 1.5)
    disp('>> x = 3;')
    x = 3;
    disp('>> u = (3*x-3)/2')
    u = (3*x-3)/2
    disp('>> distance')
    distance
    assert(u == 3 && distance == 1.5)
    disp('>> distance = abs(u)')
    distance = abs(u)
    assert(distance == 3)

    disp('【2.3.1　改变 abs 的实参，比较距离和往返路程】')
    disp('>> x = 0;')
    x = 0;
    disp('>> whole = abs((3*x-3)/2)')
    whole = abs((3*x-3)/2)
    disp('>> part = (abs(3*x)-3)/2')
    part = (abs(3*x)-3)/2
    disp('>> roundTrip = 2*abs((3*x-3)/2)')
    roundTrip = 2*abs((3*x-3)/2)
    assert(whole == 1.5 && part == -1.5 && roundTrip == 3)

    disp('【2.3.2　运行电子尺脚本，检查距离的尺寸和类型】')
    disp('>> ruler_call')
    run(fullfile(root,'variables','examples','ruler_call.m'))
    assert(x == 0 && u == -1.5 && distance == 1.5)
    assert(isequal(dims,[1 1]) && strcmp(kind,'double'))
    disp('【2.3.2　把距离另存，再观察 ans】')
    disp('>> u = -1.5;')
    u = -1.5;
    disp('>> abs(u)')
    abs(u)
    disp('>> saved = ans;')
    saved = ans;
    disp('>> size(saved)')
    size(saved)
    assert(isequal(ans,[1 1]))
    disp('>> class(saved)')
    class(saved)
    disp('>> saved')
    saved
    assert(strcmp(ans,'double') && saved == 1.5)

    disp('【2.3.3　记录表的尺寸与尺寸向量的大小】')
    disp('>> t = [0;1;2;3;5];')
    t = [0;1;2;3;5];
    disp('>> c = [1;3;-1;5;7];')
    c = [1;3;-1;5;7];
    disp('>> D = [t c];')
    D = [t c];
    disp('>> dims = size(D)')
    dims = size(D)
    disp('>> [rows,cols] = size(D)')
    [rows,cols] = size(D)
    disp('>> shape = size(dims)')
    shape = size(dims)
    assert(isequal(dims,[5 2]) && rows == 5 && cols == 2 && isequal(shape,[1 2]))
    disp('【2.3.3　指定维度、交换接收变量和跳过第一项】')
    disp('>> r = size(D,1)')
    r = size(D,1)
    disp('>> n = size(D,2)')
    n = size(D,2)
    disp('>> [cols,rows] = size(D)')
    [cols,rows] = size(D)
    disp('>> [~,nCols] = size(D)')
    [~,nCols] = size(D)
    assert(r == 5 && n == 2 && cols == r && rows == n && nCols == n)

    disp('【2.3.4　每包三帧，先交换实参，再比较分步和嵌套写法】')
    disp('>> a = rem(7,3)')
    a = rem(7,3)
    disp('>> b = rem(3,7)')
    b = rem(3,7)
    disp('>> frames = size(D,1)')
    frames = size(D,1)
    disp('>> left = rem(frames,3)')
    left = rem(frames,3)
    disp('>> check = rem(size(D,1),3)')
    check = rem(size(D,1),3)
    assert(a == 1 && b == 3 && frames == 5 && left == 2 && check == left)
    shadowed_size_check

    disp('【2.3.5　负向位移更远，查最大距离、序号和原值】')
    disp('>> u = [1 -4 3 -2];')
    u = [1 -4 3 -2];
    disp('>> mag = abs(u)')
    mag = abs(u)
    disp('>> [peak,k] = max(mag)')
    [peak,k] = max(mag)
    disp('>> atPeak = u(k)')
    atPeak = u(k)
    disp('>> other = abs(max(u))')
    other = abs(max(u))
    assert(isequal(mag,[1 4 3 2]) && peak == 4 && k == 2 && atPeak == -4 && other == 3)
    disp('【2.3.5　正负同距，比较首次达到的位置】')
    disp('>> u = [1 -4 3 4];')
    u = [1 -4 3 4];
    disp('>> [peak,k] = max(abs(u))')
    [peak,k] = max(abs(u))
    disp('>> atPeak = u(k)')
    atPeak = u(k)
    disp('>> [top,j] = max(u)')
    [top,j] = max(u)
    disp('>> other = abs(top)')
    other = abs(top)
    assert(peak == 4 && k == 2 && atPeak == -4 && top == 4 && j == 4 && other == peak)

    disp('【2.3.6　读程序】改码后，哪些值变了')
    disp('>> x = 3;')
    x = 3;
    disp('>> u = (3*x-3)/2;')
    u = (3*x-3)/2;
    disp('>> abs(u)')
    abs(u)
    disp('>> d = ans;')
    d = ans;
    disp('>> x = 0;')
    x = 0;
    disp('>> abs((3*x-3)/2)')
    abs((3*x-3)/2)
    disp('>> u')
    u
    disp('>> d')
    d
    assert(x == 0 && u == 3 && d == 3 && ans == 1.5)
    disp('【2.3.6　写程序】查最大距离的首次位置和剩余帧数')
    disp('>> v = [-2 1 -5 4 5 -3 0 2];')
    v = [-2 1 -5 4 5 -3 0 2];
    disp('>> [peak,k] = max(abs(v))')
    [peak,k] = max(abs(v))
    disp('>> signedValue = v(k)')
    signedValue = v(k)
    disp('>> left = rem(size(v,2),3)')
    left = rem(size(v,2),3)
    assert(peak == 5 && k == 3 && signedValue == -5 && left == 2)
end

function shadowed_size_check
    % 单独解析每次对 size 的引用，避免函数预先把所有引用绑定为局部变量。
    disp('【2.3.4　同名变量使调用变成取下标】')
    disp('>> size = 9;')
    eval('size = 9;')
    disp('>> size(1)')
    eval('size(1)')
    assert(ans == 9)
    disp('>> size([2 3 4])')
    try
        eval('size([2 3 4])')
        error('calls:ExpectedIndexError','本例应检出下标越界')
    catch err
        assert(strcmp(err.identifier,'MATLAB:badsubscript'))
        disp(err.message)
    end
    disp('【2.3.4　检查同名变量，定向清除后重试】')
    disp('>> whos size')
    whos size
    disp('>> clear size')
    clear size
    disp('>> size(1)')
    eval('size(1)')
    assert(isequal(ans,[1 1]))
    disp('>> size([2 3 4])')
    eval('size([2 3 4])')
    assert(isequal(ans,[1 3]))
end

function precision_check(root)
    format short
    disp('【2.4.1　数值同为 2，查看三个标量的类型和字节数】')
    disp('>> plain = 2')
    plain = 2
    disp('>> raw = int16(plain)')
    raw = int16(plain)
    disp('>> x = double(raw)')
    x = double(raw)
    disp('>> whos plain raw x')
    whos plain raw x
    assert(isa(plain,'double') && isa(raw,'int16') && isa(x,'double'))
    assert(plain == 2 && raw == 2 && x == plain)

    disp('【2.4.1　运行 inspect_code，比较两条换算路线，单位 mm】')
    disp('>> inspect_code')
    run(fullfile(root,'variables','examples','inspect_code.m'))
    assert(isa(raw,'int16') && raw == 2 && isa(x,'double') && x == 2)
    assert(isa(late,'double') && late == 2 && isa(travel,'double') && travel == 1.5)

    disp('【2.4.2　拆开乘法、减法和除法，检查商与返回值】')
    disp('>> raw = int16(2);')
    raw = int16(2);
    disp('>> product = 3*raw')
    product = 3*raw
    disp('>> top = product-3')
    top = product-3
    disp('>> q = top/2')
    q = top/2
    disp('>> late = double(q)')
    late = double(q)
    disp('>> fraction = double(top)/2')
    fraction = double(top)/2
    disp('>> class(late)')
    class(late)
    assert(isa(product,'int16') && product == 6 && isa(top,'int16') && top == 3)
    assert(isa(q,'int16') && q == 2 && isa(late,'double') && late == 2)
    assert(isa(fraction,'double') && fraction == 1.5)

    disp('【2.4.2　从码 3 换到码 0，复算有向位移，单位 mm】')
    disp('>> raw = int16(3);')
    raw = int16(3);
    disp('>> late = double((3*raw-3)/2)')
    late = double((3*raw-3)/2)
    disp('>> travel = (3*double(raw)-3)/2')
    travel = (3*double(raw)-3)/2
    assert(late == 3 && travel == 3)
    disp('>> raw = int16(0);')
    raw = int16(0);
    disp('>> late = double((3*raw-3)/2)')
    late = double((3*raw-3)/2)
    disp('>> travel = (3*double(raw)-3)/2')
    travel = (3*double(raw)-3)/2
    assert(late == -2 && travel == -1.5)

    disp('【2.4.2　拼成一行后，再读原变量】')
    disp('>> product = int16(6);')
    product = int16(6);
    disp('>> top = int16(3);')
    top = int16(3);
    disp('>> fraction = double(top)/2;')
    fraction = double(top)/2;
    disp('>> row = [product top fraction]')
    row = [product top fraction]
    disp('>> class(row)')
    class(row)
    disp('>> fraction')
    fraction
    disp('>> safe = [double(product) double(top) fraction]')
    safe = [double(product) double(top) fraction]
    assert(isa(row,'int16') && isequal(double(row),[6 3 2]))
    assert(isa(fraction,'double') && fraction == 1.5)
    assert(isa(safe,'double') && isequal(safe,[6 3 1.5]))

    disp('【2.4.3　查两种整数能表示的最小值与最大值】')
    disp('>> lo = intmin(''int16'')')
    lo = intmin('int16')
    disp('>> hi = intmax(''int16'')')
    hi = intmax('int16')
    disp('>> first = intmin(''uint8'')')
    first = intmin('uint8')
    disp('>> last = intmax(''uint8'')')
    last = intmax('uint8')
    assert(isa(lo,'int16') && isa(hi,'int16') && lo == -32768 && hi == 32767)
    assert(isa(first,'uint8') && isa(last,'uint8') && first == 0 && last == 255)

    disp('【2.4.3　比较 int16 舍入和 fix 向零截断】')
    disp('>> a = [-2.5 -2.4 2.4 2.5];')
    a = [-2.5 -2.4 2.4 2.5];
    disp('>> r = int16(a)')
    r = int16(a)
    disp('>> z = fix(a)')
    z = fix(a)
    disp('>> class(z)')
    class(z)
    disp('>> a')
    a
    assert(isa(r,'int16') && isequal(double(r),[-3 -2 2 3]))
    assert(isa(z,'double') && isequal(z,[-2 -2 2 2]))
    assert(isequal(a,[-2.5 -2.4 2.4 2.5]))

    disp('【2.4.3　越过字节范围，再转回双精度】')
    disp('>> decoded = [-1 -0.5 0 0.4 0.5 2.5 255 255.5 300];')
    decoded = [-1 -0.5 0 0.4 0.5 2.5 255 255.5 300];
    disp('>> packed = uint8(decoded)')
    packed = uint8(decoded)
    disp('>> again = double(packed)')
    again = double(packed)
    disp('>> decoded')
    decoded
    assert(isa(packed,'uint8') && isa(again,'double'))
    assert(isequal(again,[0 0 0 0 1 3 255 255 255]))
    assert(isequal(decoded,[-1 -0.5 0 0.4 0.5 2.5 255 255.5 300]))

    disp('【2.4.4　乘法先达到上限，检查原码是否还在】')
    disp('>> raw = int16(20000);')
    raw = int16(20000);
    disp('>> product = 3*raw')
    product = 3*raw
    disp('>> late = double(product)')
    late = double(product)
    disp('>> early = 3*double(raw)')
    early = 3*double(raw)
    disp('>> raw')
    raw
    assert(isa(raw,'int16') && raw == 20000 && isa(product,'int16') && product == 32767)
    assert(isa(late,'double') && late == 32767 && isa(early,'double') && early == 60000)

    disp('【2.4.4　从 254 和 255 出发各加一】')
    disp('>> byte = uint8(254);')
    byte = uint8(254);
    disp('>> [double(byte+1) double(byte)+1]')
    [double(byte+1) double(byte)+1]
    assert(isa(byte+1,'uint8') && isa(ans,'double') && isequal(ans,[255 255]))
    disp('>> byte = uint8(255);')
    byte = uint8(255);
    disp('>> [double(byte+1) double(byte)+1]')
    [double(byte+1) double(byte)+1]
    assert(isa(byte+1,'uint8') && isa(ans,'double') && isequal(ans,[255 256]))

    disp('【2.4.4　整数与单精度数直接相加】')
    disp('>> raw = int16(2);')
    raw = int16(2);
    disp('>> bias = single(0.5);')
    bias = single(0.5);
    disp('>> raw+bias')
    try
        raw+bias
        error('precision:ExpectedMixedClasses','本例应检出整型与单精度混算错误')
    catch err
        assert(strcmp(err.identifier,'MATLAB:mixedClasses'))
        disp(err.message)
    end
    disp('【2.4.4　查两个操作数的类型，先转换再相加】')
    disp('>> whos raw bias')
    whos raw bias
    disp('>> adjusted = double(raw)+double(bias)')
    adjusted = double(raw)+double(bias)
    disp('>> class(adjusted)')
    class(adjusted)
    assert(isa(raw,'int16') && raw == 2 && isa(bias,'single') && bias == 0.5)
    assert(isa(adjusted,'double') && adjusted == 2.5)

    disp('【2.4.5　短显示下计算单精度保存前后的差】')
    disp('>> format short')
    format short
    disp('>> ref = 0.1')
    ref = 0.1
    disp('>> device = single(ref)')
    device = single(ref)
    disp('>> whos ref device')
    whos ref device
    disp('>> gap = abs(double(device)-ref)')
    gap = abs(double(device)-ref)
    assert(isa(ref,'double') && ref == 0.1 && isa(device,'single'))
    assert(isa(gap,'double') && gap > 1e-9 && gap < 2e-9)

    disp('【2.4.5　显示更多位数，再恢复短显示】')
    disp('>> format long')
    format long
    disp('>> ref')
    ref
    disp('>> double(device)')
    double(device)
    disp('>> gap')
    gap
    disp('>> format short')
    format short
    disp('>> gap')
    gap
    assert(ref == 0.1 && isequal(device,single(0.1)))
    assert(gap == abs(double(device)-ref) && gap > 1e-9 && gap < 2e-9)

    disp('【2.4.6　比较先转时刻与先求间隔，单位 ms】')
    disp('>> tick = 2^24;')
    tick = 2^24;
    disp('>> last = tick+1;')
    last = tick+1;
    disp('>> last-tick')
    last-tick
    disp('>> after = single(last)-single(tick)')
    after = single(last)-single(tick)
    disp('>> before = single(last-tick)')
    before = single(last-tick)
    assert(last-tick == 1 && double(single(last)) == tick)
    assert(isa(after,'single') && after == 0 && isa(before,'single') && before == 1)

    disp('【2.4.6　查单精度间距与五个时刻的相对位置，单位 ms】')
    disp('>> tick = 2^24;')
    tick = 2^24;
    disp('>> flintmax(''single'')')
    flintmax('single')
    assert(isa(ans,'single') && ans == tick)
    disp('>> eps(single(tick))')
    eps(single(tick))
    assert(ans == 2)
    disp('>> eps(single(2^25))')
    eps(single(2^25))
    assert(ans == 4)
    disp('>> offset = [0 1 2 3 4];')
    offset = [0 1 2 3 4];
    disp('>> delta = double(single(tick+offset))-tick')
    delta = double(single(tick+offset))-tick
    assert(isa(delta,'double') && isequal(delta,[0 0 2 4 4]))
    % 单独保存偏移量能保住各个毫秒，加回起点时也要用双精度。
    assert(isequal(double(single(offset)),offset))
    assert(isa(tick+single(1),'single') && double(tick+single(1))-tick == 0)
    assert(tick+double(single(1))-tick == 1)

    disp('【2.4.7　读程序，定位乘法与拼接两处信息损失】')
    disp('>> raw = uint8(201);')
    raw = uint8(201);
    disp('>> a = double(2*raw)/4')
    a = double(2*raw)/4
    disp('>> b = 2*double(raw)/4')
    b = 2*double(raw)/4
    disp('>> c = [raw b]')
    c = [raw b]
    disp('>> b')
    b
    assert(isa(raw,'uint8') && raw == 201 && double(2*raw) == 255)
    assert(isa(a,'double') && a == 63.75 && isa(b,'double') && b == 100.5)
    assert(isa(c,'uint8') && isequal(double(c),[201 101]))

    disp('【2.4.8　写程序，保存三毫秒间隔】')
    disp('>> t0 = 2^25;')
    t0 = 2^25;
    disp('>> t1 = t0+3;')
    t1 = t0+3;
    disp('>> stored = single(t1-t0)')
    stored = single(t1-t0)
    disp('>> wrong = single(t1)-single(t0)')
    wrong = single(t1)-single(t0)
    disp('>> gap = abs(double(wrong)-(t1-t0))')
    gap = abs(double(wrong)-(t1-t0))
    assert(isa(stored,'single') && stored == 3 && isa(wrong,'single') && wrong == 4)
    assert(isa(gap,'double') && gap == 1 && t1-t0 == 3)

    % 同一条错误路线下，不同的原码或间隔可以留下相同记录。
    assert(double(2*uint8(200))/4 == a && 2*double(c(1))/4 == b)
    assert(abs(double(stored)-(t1-t0)) == 0)
    % 两组存档相同，原间隔各自允许的估计范围却不相交。
    secondEnd = t0+5;
    tolerance = 0.5;
    assert(single(secondEnd) == single(t1) && double(single(t1))-double(single(t0)) == 4)
    assert(t1-t0+tolerance < secondEnd-t0-tolerance)
    assert(eps(single(t0+4)) == 4 && eps(single(2^26)) == 8)
    assert(flintmax('double') == 2^53)
    assert(isequal([uint8(7) 1.5],uint8([7 2])))
    assert(isequal(int16(2)+double(single(0.5)),int16(3)))
end

function missing_lamp_check
    % 新工作区没有灯的旧值，避免同一函数先赋值再 clear 改变报错标识。
    disp('>> clear lamp')
    clear lamp
    disp('>> temp = 79;')
    temp = 79;
    disp('>> hot = temp >= 80;')
    hot = temp >= 80;
    disp('>> if hot')
    disp('>>     lamp = true;')
    disp('>> end')
    if hot
        lamp = true;
    end
    disp('>> hot')
    hot
    assert(~hot && ~exist('lamp','var'))
    disp('>> lamp')
    try
        lamp
        error('logic:ExpectedMissingLamp','首次低温不应创建未初始化的灯变量')
    catch err
        assert(strcmp(err.identifier,'MATLAB:UndefinedFunction'))
        disp(err.message)
    end
end

function logic_check(root)
    format short
    disp('【2.5.1　原码 0 与两个问题】')
    disp('>> code = 0;')
    code = 0;
    disp('>> atZero = code == 0')
    atZero = code == 0
    disp('>> failed = code == -1')
    failed = code == -1
    disp('>> class(atZero)')
    class(atZero)
    disp('>> size(atZero)')
    size(atZero)
    assert(islogical(atZero) && isscalar(atZero) && atZero && ~failed && code == 0)

    disp('【2.5.1　转换前识别故障码】')
    disp('>> code = -1;')
    code = -1;
    disp('>> notFault = code ~= -1')
    notFault = code ~= -1
    disp('>> saved = uint8(code)')
    saved = uint8(code)
    disp('>> saved == 0')
    saved == 0
    assert(~notFault && code == -1 && isa(saved,'uint8') && ans)
    disp('>> code = 0;')
    code = 0;
    disp('>> uint8(code)')
    uint8(code)
    assert(isa(ans,'uint8') && ans == saved && code == 0)

    disp('【2.5.1　比较和覆盖】')
    disp('>> code = 7;')
    code = 7;
    disp('>> code == 0')
    code == 0
    disp('>> code')
    code
    assert(islogical(ans) && ~ans && code == 7)
    disp('>> code = 0')
    code = 0
    disp('>> code')
    code
    assert(code == 0)

    disp('【2.5.1　赋值不能藏进比较】')
    disp('>> code = 7;')
    code = 7;
    disp('>> atZero = (code = 0)')
    % 在独立语句中捕获语法错误，避免整份复算程序无法解析。
    try
        eval('atZero = (code = 0)')
        error('logic:ExpectedSyntaxError','括号内的单个等号应引发语法错误')
    catch err
        assert(strcmp(err.identifier,'MATLAB:lang:InvalidEqualsInParens'))
        disp(err.message)
    end
    assert(code == 7)

    disp('【2.5.1　恢复原码与改正】')
    disp('>> code = 7;')
    code = 7;
    disp('>> atZero = (code == 0)')
    atZero = (code == 0)
    disp('>> code')
    code
    assert(islogical(atZero) && ~atZero && code == 7)

    disp('【2.5.2　上限和越过上限的第一个数】')
    disp('>> code = 255;')
    code = 255;
    disp('>> [code < 255, code <= 255, code > 255, code >= 255]')
    [code < 255, code <= 255, code > 255, code >= 255]
    assert(islogical(ans) && isequal(ans,[0 1 0 1]))
    disp('>> code = 256;')
    code = 256;
    disp('>> [code < 255, code <= 255, code > 255, code >= 255]')
    [code < 255, code <= 255, code > 255, code >= 255]
    assert(islogical(ans) && isequal(ans,[0 0 1 1]))

    disp('【2.5.2　三个相邻温度】')
    disp('>> limit = 80;')
    limit = 80;
    disp('>> temp = 79;')
    temp = 79;
    disp('>> [temp > limit, temp >= limit]')
    [temp > limit, temp >= limit]
    assert(isequal(ans,[0 0]))
    disp('>> temp = 80;')
    temp = 80;
    disp('>> [temp > limit, temp >= limit]')
    [temp > limit, temp >= limit]
    assert(isequal(ans,[0 1]))
    disp('>> temp = 81;')
    temp = 81;
    disp('>> [temp > limit, temp >= limit]')
    [temp > limit, temp >= limit]
    assert(isequal(ans,[1 1]))

    disp('【2.5.2　双侧偏差与端点】')
    disp('>> a = 9.75;')
    a = 9.75;
    disp('>> b = 10;')
    b = 10;
    disp('>> gap = abs(a-b)')
    gap = abs(a-b)
    disp('>> a == b')
    a == b
    assert(gap == 0.25 && ~ans)
    disp('>> gap <= 0.25')
    gap <= 0.25
    assert(ans)
    disp('>> a = 9.5;')
    a = 9.5;
    disp('>> [a-b <= 0.25, abs(a-b) <= 0.25]')
    [a-b <= 0.25, abs(a-b) <= 0.25]
    assert(isequal(ans,[1 0]))

    disp('【2.5.3　确认类型和尺寸】')
    disp('>> flag = true')
    flag = true
    disp('>> one = 1')
    one = 1
    disp('>> class(flag)')
    class(flag)
    disp('>> class(one)')
    class(one)
    disp('>> size(flag)')
    size(flag)
    disp('>> size(one)')
    size(one)
    assert(islogical(flag) && flag && isa(one,'double') && one == 1)

    disp('【2.5.3　单独查看假】')
    disp('>> off = false')
    off = false
    disp('>> class(off)')
    class(off)
    assert(islogical(off) && ~off && isscalar(flag) && isscalar(one))

    disp('【2.5.3　数值转逻辑和排除故障】')
    disp('>> code = -1;')
    code = -1;
    disp('>> [logical(code), code ~= -1]')
    [logical(code), code ~= -1]
    assert(islogical(ans) && isequal(ans,[1 0]))
    disp('>> code = 0;')
    code = 0;
    disp('>> [logical(code), code ~= -1]')
    [logical(code), code ~= -1]
    assert(isequal(ans,[0 1]))
    disp('>> code = 256;')
    code = 256;
    disp('>> [logical(code), code ~= -1]')
    [logical(code), code ~= -1]
    assert(isequal(ans,[1 1]))

    disp('【2.5.3　改掉原码，再算一次】')
    disp('>> code = 0;')
    code = 0;
    disp('>> atZero = code == 0;')
    atZero = code == 0;
    disp('>> code = -1;')
    code = -1;
    disp('>> atZero')
    atZero
    assert(atZero && code == -1)
    disp('>> atZero = code == 0')
    atZero = code == 0
    disp('>> notFault = code ~= -1')
    notFault = code ~= -1
    assert(~atZero && ~notFault && code == -1)

    lampScript = fullfile(root,'variables','examples','lamp_once.m');
    disp('【2.5.4　达到门限】')
    disp('>> temp = 80;')
    temp = 80;
    disp('>> lamp_once')
    run(lampScript)
    assert(limit == 80 && islogical(hot) && hot && islogical(lamp) && lamp)

    disp('【2.5.4　降低一度】')
    disp('>> temp = 79;')
    temp = 79;
    disp('>> lamp_once')
    run(lampScript)
    assert(~hot && ~lamp)

    disp('【2.5.4　缺少复位，先高后低】')
    disp('>> temp = 81;')
    temp = 81;
    disp('>> hot = temp >= 80;')
    hot = temp >= 80;
    disp('>> if hot')
    disp('>>     lamp = true;')
    disp('>> end')
    if hot
        lamp = true;
    end
    assert(hot && lamp)
    disp('>> temp = 79;')
    temp = 79;
    disp('>> hot = temp >= 80;')
    hot = temp >= 80;
    disp('>> if hot')
    disp('>>     lamp = true;')
    disp('>> end')
    if hot
        lamp = true;
    end
    disp('>> hot')
    hot
    disp('>> lamp')
    lamp
    assert(~hot && lamp)

    disp('【2.5.4　没有旧灯值】')
    missing_lamp_check

    disp('【2.5.4　恢复复位再测两次】')
    disp('>> temp = 81;')
    temp = 81;
    disp('>> lamp_once')
    run(lampScript)
    assert(hot && lamp)
    disp('>> temp = 79;')
    temp = 79;
    disp('>> lamp_once')
    run(lampScript)
    assert(~hot && ~lamp)

    disp('【2.5.4　练习一　读旧判断】')
    disp('>> v = 12;')
    v = 12;
    disp('>> low = v < 12;')
    low = v < 12;
    disp('>> v = 11;')
    v = 11;
    disp('>> low')
    low
    disp('>> class(low)')
    class(low)
    assert(islogical(low) && ~low && v == 11)
    disp('>> low = v < 12')
    low = v < 12
    disp('>> v')
    v
    assert(low && v == 11)

    disp('【2.5.4　练习二　辨认边界】')
    disp('>> limit = 5;')
    limit = 5;
    disp('>> v = 4;')
    v = 4;
    disp('>> [v < limit, v <= limit]')
    [v < limit, v <= limit]
    assert(isequal(ans,[1 1]))
    disp('>> v = 6;')
    v = 6;
    disp('>> [v < limit, v <= limit]')
    [v < limit, v <= limit]
    assert(isequal(ans,[0 0]))
    disp('>> v = 5;')
    v = 5;
    disp('>> [v < limit, v <= limit]')
    [v < limit, v <= limit]
    assert(isequal(ans,[0 1]))

    disp('【2.5.4　练习三　反向位移】')
    disp('>> raw = -2;')
    raw = -2;
    disp('>> reverse = raw < 0;')
    reverse = raw < 0;
    disp('>> distance = raw;')
    distance = raw;
    disp('>> if reverse')
    disp('>>     distance = -raw;')
    disp('>> end')
    if reverse
        distance = -raw;
    end
    disp('>> raw')
    raw
    disp('>> reverse')
    reverse
    disp('>> distance')
    distance
    assert(raw == -2 && reverse && distance == 2)

    disp('【2.5.4　练习三　正向位移】')
    disp('>> raw = 3;')
    raw = 3;
    disp('>> reverse = raw < 0;')
    reverse = raw < 0;
    disp('>> distance = raw;')
    distance = raw;
    disp('>> if reverse')
    disp('>>     distance = -raw;')
    disp('>> end')
    if reverse
        distance = -raw;
    end
    disp('>> raw')
    raw
    disp('>> reverse')
    reverse
    disp('>> distance')
    distance
    assert(raw == 3 && ~reverse && distance == 3)

    short_circuit_check(root)

    disp('【2.7　逐帧标志、归约和操作符选择】')
    disp('>> frame_flags')
    disp('完整分节复算与错误对照见同目录 frame_flags.txt。')

    disp('【2.8.1　两种引号，分别查类型、大小和文本长度】')
    disp('>> chars = ''12'';')
    chars = '12';
    disp('>> s = "12";')
    s = "12";
    disp('>> class(chars)')
    class(chars)
    disp('>> class(s)')
    class(s)
    disp('>> size(chars)')
    size(chars)
    disp('>> size(s)')
    size(s)
    disp('>> [strlength(chars), strlength(s)]')
    [strlength(chars), strlength(s)]
    assert(ischar(chars) && isequal(size(chars),[1 2]) && isstring(s) && isscalar(s))
    assert(isequal(ans,[2 2]))

    disp('【2.8.1　字符编码和读数，交换字符顺序再核对】')
    disp('>> chars = ''12'';')
    chars = '12';
    disp('>> codes = double(chars)')
    codes = double(chars)
    disp('>> reading = str2double(chars)')
    reading = str2double(chars)
    disp('>> next = reading + 1')
    next = reading + 1
    disp('>> double(''21'')')
    double('21')
    disp('>> str2double(''21'')')
    str2double('21')
    assert(isequal(codes,[49 50]) && reading == 12 && next == 13)
    assert(isequal(double('21'),[50 49]) && ans == 21)

    disp('【2.8.1　只留一个数字，比较转换结果】')
    disp('>> s = "3";')
    s = "3";
    disp('>> double(''3'')')
    double('3')
    disp('>> double(s)')
    double(s)
    disp('>> double("0")')
    double("0")
    disp('>> str2double(''3'')')
    str2double('3')
    disp('>> str2double(s)')
    str2double(s)
    assert(double('3') == 51 && double(s) == 3 && double("0") == 0)
    assert(str2double('3') == 3 && ans == 3)

    disp('【2.8.2　扣去半格后再转为字节】')
    disp('>> s = "3";')
    s = "3";
    disp('>> corrected = str2double(s) - 0.5')
    corrected = str2double(s) - 0.5
    disp('>> stored = uint8(corrected)')
    stored = uint8(corrected)
    assert(corrected == 2.5 && isa(stored,'uint8') && stored == 3)
    disp('>> s = "0";')
    s = "0";
    disp('>> corrected = str2double(s) - 0.5')
    corrected = str2double(s) - 0.5
    disp('>> stored = uint8(corrected)')
    stored = uint8(corrected)
    assert(corrected == -0.5 && isa(stored,'uint8') && stored == 0)

    disp('【2.8.2　通道标签的前导零】')
    disp('>> tag = "03";')
    tag = "03";
    disp('>> sameText = tag == "3"')
    sameText = tag == "3"
    disp('>> sameValue = str2double(tag) == str2double("3")')
    sameValue = str2double(tag) == str2double("3")
    disp('>> tag')
    tag
    assert(~sameText && sameValue && tag == "03")

    disp('【2.8.2　读数解析失败】')
    disp('>> field = "ERR";')
    field = "ERR";
    disp('>> reading = str2double(field)')
    reading = str2double(field)
    disp('>> bad = isnan(reading)')
    bad = isnan(reading)
    disp('>> equal = reading == NaN')
    equal = reading == NaN
    assert(isnan(reading) && bad && ~equal && field == "ERR")

    disp('【2.8.3　读程序，两项条件是否落在同一帧】')
    disp('>> x = [-1 1.5 256];')
    x = [-1 1.5 256];
    disp('>> r = (x >= 0) & (x <= 255);')
    r = (x >= 0) & (x <= 255);
    disp('>> w = x == fix(x);')
    w = x == fix(x);
    disp('>> a = any(r) & any(w)')
    a = any(r) & any(w)
    disp('>> b = any(r & w)')
    b = any(r & w)
    disp('>> c = ~any(r & w)')
    c = ~any(r & w)
    assert(isequal(r,[0 1 0]) && isequal(w,[1 0 1]))
    assert(a && ~b && c)

    disp('【2.8.4　写程序，保留原码、有效标志和通道标签】')
    disp('>> channel = "03";')
    channel = "03";
    disp('>> raw = [str2double("-1") str2double("0") str2double("3")]')
    raw = [str2double("-1") str2double("0") str2double("3")]
    disp('>> valid = (raw >= 0) & (raw <= 255) & (raw == fix(raw))')
    valid = (raw >= 0) & (raw <= 255) & (raw == fix(raw))
    disp('>> firstOK = ~isempty(raw) && valid(1)')
    firstOK = ~isempty(raw) && valid(1)
    disp('>> channel')
    channel
    assert(isa(raw,'double') && isequal(raw,[-1 0 3]))
    assert(islogical(valid) && isequal(valid,[0 1 1]) && ~firstOK)
    assert(isstring(channel) && channel == "03")

    % 四组输入依次为假假、假真、真假、真真。
    A = logical([0 0 1 1]);
    B = logical([0 1 0 1]);
    assert(isequal(A | B,[0 1 1 1]) && isequal(A & B,[0 0 0 1]))
    assert(isequal(xor(A,B),[0 1 1 0]) && isequal(~A,[1 1 0 0]))
    assert(isequal(~(A & B),~A | ~B) && isequal(~(A | B),~A & ~B))
    x = 2;
    assert((~x == 1) == false && ~(x == 1))

    % 只调换首尾两个数，核对短路条件读取的位置。
    v = [1 3];
    hit = ~isempty(v) && (v(1) >= 3);
    retry = isempty(v) || (v(1) < 3);
    assert(~hit && retry)

    % 若先转成字节，故障与有效的零将无法区分。
    bytes = uint8(raw);
    assert(isequal(bytes,uint8([0 0 3])) && valid(1) ~= valid(2))

    % 没有一项需要比较时，逐项运算仍能完成，不能取首项。
    raw = [];
    valid = (raw >= 0) & (raw <= 255) & (raw == fix(raw));
    firstOK = ~isempty(raw) && valid(1);
    assert(isequal(size(fix(raw)),[0 0]) && isequal(size(valid),[0 0]))
    assert(islogical(valid) && ~firstOK && all(valid) && ~any(valid))

    % 做完空包变式，重跑练习原清单，确认三帧已恢复。
    channel = "03";
    raw = [str2double("-1") str2double("0") str2double("3")];
    valid = (raw >= 0) & (raw <= 255) & (raw == fix(raw));
    firstOK = ~isempty(raw) && valid(1);
    assert(isequal(raw,[-1 0 3]) && isequal(valid,[0 1 1]))
    assert(~firstOK && channel == "03")

    % 变式只改中间的数。两种判断碰巧给出相同结果。
    x = [-1 0 256];
    r = (x >= 0) & (x <= 255);
    w = x == fix(x);
    assert((any(r) & any(w)) && any(r & w))
end

function short_circuit_check(root)
    disp('【2.6.1　温度未到而电流已到】')
    disp('>> temp = 79; amps = 3;')
    temp = 79; amps = 3;
    disp('>> hot = temp >= 80;')
    hot = temp >= 80;
    disp('>> high = amps >= 3;')
    high = amps >= 3;
    disp('>> alarm = hot || high;')
    alarm = hot || high;
    disp('>> lamp = false;')
    lamp = false;
    disp('>> if alarm')
    disp('>>     lamp = true;')
    disp('>> end')
    if alarm
        lamp = true;
    end
    disp('>> [hot high alarm lamp]')
    [hot high alarm lamp]
    assert(islogical(ans) && isequal(ans,[0 1 1 1]))

    disp('【2.6.1　两路同时达到门限】')
    disp('>> temp = 80; amps = 3;')
    temp = 80; amps = 3;
    disp('>> hot = temp >= 80;')
    hot = temp >= 80;
    disp('>> high = amps >= 3;')
    high = amps >= 3;
    disp('>> alarm = hot || high;')
    alarm = hot || high;
    disp('>> lamp = false;')
    lamp = false;
    disp('>> if alarm')
    disp('>>     lamp = true;')
    disp('>> end')
    if alarm
        lamp = true;
    end
    disp('>> [hot high alarm lamp]')
    [hot high alarm lamp]
    assert(islogical(ans) && isequal(ans,[1 1 1 1]))

    disp('【2.6.1　首项和空数组】')
    disp('>> v = [3 1];')
    v = [3 1];
    disp('>> v(1)')
    v(1)
    disp('>> isempty(v)')
    isempty(v)
    assert(v(1) == 3 && ~ans)
    disp('>> v = [];')
    v = [];
    disp('>> size(v)')
    size(v)
    disp('>> isempty(v)')
    isempty(v)
    assert(ans && isequal(size(v),[0 0]))

    disp('【2.6.1　空包与两种首码的重试判据】')
    disp('>> v = [];')
    v = [];
    disp('>> retry = isempty(v) || (v(1) < 3)')
    retry = isempty(v) || (v(1) < 3)
    assert(retry)
    disp('>> v = [3 1];')
    v = [3 1];
    disp('>> retry = isempty(v) || (v(1) < 3)')
    retry = isempty(v) || (v(1) < 3)
    assert(~retry)
    disp('>> v = [1 3];')
    v = [1 3];
    disp('>> retry = isempty(v) || (v(1) < 3)')
    retry = isempty(v) || (v(1) < 3)
    assert(retry)

    disp('【2.6.2　使能后等待就绪】')
    disp('>> enabled = true; ready = false;')
    enabled = true; ready = false;
    disp('>> start = enabled && ready')
    start = enabled && ready
    assert(~start)
    disp('>> ready = true;')
    ready = true;
    disp('>> start = enabled && ready')
    start = enabled && ready
    assert(start)

    disp('【2.6.2　从空包到首码为 3】')
    disp('>> v = [];')
    v = [];
    disp('>> hasData = isempty(v) == false;')
    hasData = isempty(v) == false;
    disp('>> hit = hasData && (v(1) >= 3)')
    hit = hasData && (v(1) >= 3)
    assert(~hasData && ~hit)
    disp('>> v = [3 1];')
    v = [3 1];
    disp('>> hasData = isempty(v) == false;')
    hasData = isempty(v) == false;
    disp('>> hit = hasData && (v(1) >= 3)')
    hit = hasData && (v(1) >= 3)
    assert(hasData && hit)

    disp('【2.6.2　只检查首码下限】')
    disp('>> v = [1 3];')
    v = [1 3];
    disp('>> hasData = isempty(v) == false;')
    hasData = isempty(v) == false;
    disp('>> hit = hasData && (v(1) >= 3)')
    hit = hasData && (v(1) >= 3)
    assert(hasData && ~hit)
    disp('>> v = 256;')
    v = 256;
    disp('>> hasData = isempty(v) == false;')
    hasData = isempty(v) == false;
    disp('>> hit = hasData && (v(1) >= 3)')
    hit = hasData && (v(1) >= 3)
    assert(hasData && hit)

    disp('【2.6.2　一排判断与一个判断的尺寸】')
    disp('>> v = [3 1];')
    v = [3 1];
    disp('>> flags = v >= 3')
    flags = v >= 3
    disp('>> size(flags)')
    size(flags)
    assert(islogical(flags) && isequal(flags,[1 0]) && isequal(ans,[1 2]))
    disp('>> size(v(1) >= 3)')
    size(v(1) >= 3)
    assert(isequal(ans,[1 1]))

    disp('【2.6.2　把整排判断交给短路与】')
    disp('>> v = [3 1];')
    v = [3 1];
    disp('>> ok = (v >= 0) && (v <= 255)')
    try
        ok = (v >= 0) && (v <= 255)
        error('logic:ExpectedScalarError','短路与应拒绝向量操作数')
    catch err
        assert(strcmp(err.identifier,'MATLAB:nonLogicalConditional'))
        disp(err.message)
    end
    assert(~isscalar(v >= 0))

    disp('【2.6.2　改为只检查首项】')
    disp('>> v = [3 1];')
    v = [3 1];
    disp('>> ok = (v(1) >= 0) && (v(1) <= 255)')
    ok = (v(1) >= 0) && (v(1) <= 255)
    assert(islogical(ok) && isscalar(ok) && ok)

    scalar_range_check
    negation_check
    guarded_index_check
    packet_action_check(root)
end

function scalar_range_check
    disp('【2.6.3　上界外的一个整数】')
    disp('>> code = 256;')
    code = 256;
    disp('>> left = 0 <= code')
    left = 0 <= code
    disp('>> inside = left && (code <= 255)')
    inside = left && (code <= 255)
    disp('>> outside = (code < 0) || (code > 255)')
    outside = (code < 0) || (code > 255)
    assert(left && ~inside && outside)

    disp('【2.6.3　左右端点分别取等】')
    disp('>> code = 0;')
    code = 0;
    disp('>> [0 <= code && code < 255, 0 < code && code <= 255]')
    [0 <= code && code < 255, 0 < code && code <= 255]
    assert(isequal(ans,[1 0]))
    disp('>> code = 255;')
    code = 255;
    disp('>> [0 <= code && code < 255, 0 < code && code <= 255]')
    [0 <= code && code < 255, 0 < code && code <= 255]
    assert(isequal(ans,[0 1]))

    disp('【2.6.3　拆开连写比较】')
    disp('>> code = 256;')
    code = 256;
    disp('>> left = 0 <= code;')
    left = 0 <= code;
    disp('>> [left, left <= 255]')
    [left, left <= 255]
    assert(isequal(ans,[1 1]))
    disp('>> wrong = 0 <= code <= 255')
    wrong = 0 <= code <= 255
    disp('>> right = 0 <= code && code <= 255')
    right = 0 <= code && code <= 255
    assert(wrong && ~right)

    disp('【2.6.3　在范围内还要看整数性】')
    disp('>> code = 2.5;')
    code = 2.5;
    disp('>> inside = 0 <= code && code <= 255;')
    inside = 0 <= code && code <= 255;
    disp('>> whole = code == fix(code);')
    whole = code == fix(code);
    disp('>> [inside whole]')
    [inside whole]
    disp('>> valid = inside && whole')
    valid = inside && whole
    assert(inside && ~whole && ~valid)

    % -1 与 256 在闭区间外，0 与 255 是首尾两个允许值。
    for code = [-1 0 255 256]
        inside = (0 <= code) && (code <= 255);
        outside = (code < 0) || (code > 255);
        assert(inside == ismember(code,[0 255]) && outside == ~inside)
        assert(0 <= code <= 255)  % 连写比较会误收两个越界码。
    end
end

function negation_check
    disp('【2.6.4　只否定使能与否定整个条件】')
    disp('>> enabled = true; ready = false;')
    enabled = true; ready = false;
    disp('>> allow = enabled && ready;')
    allow = enabled && ready;
    disp('>> local = (~enabled) && ready;')
    local = (~enabled) && ready;
    disp('>> block = ~(enabled && ready);')
    block = ~(enabled && ready);
    disp('>> [allow local block]')
    [allow local block]
    assert(isequal(ans,[0 0 1]))

    disp('【2.6.4　将否定分别移入与和或】')
    disp('>> enabled = false; ready = true;')
    enabled = false; ready = true;
    disp('>> a = ~(enabled && ready);')
    a = ~(enabled && ready);
    disp('>> b = (~enabled) || (~ready);')
    b = (~enabled) || (~ready);
    disp('>> c = ~(enabled || ready);')
    c = ~(enabled || ready);
    disp('>> d = (~enabled) && (~ready);')
    d = (~enabled) && (~ready);
    disp('>> [a b c d]')
    [a b c d]
    assert(isequal(ans,[1 1 0 0]))

    disp('【2.6.4　取反和排除故障码】')
    disp('>> code = -1;')
    code = -1;
    disp('>> [~code, code ~= -1, ~(code == -1)]')
    [~code, code ~= -1, ~(code == -1)]
    assert(isequal(ans,[0 0 0]))
    disp('>> code = 0;')
    code = 0;
    disp('>> [~code, code ~= -1, ~(code == -1)]')
    [~code, code ~= -1, ~(code == -1)]
    assert(isequal(ans,[1 1 1]))
    disp('>> code = 256;')
    code = 256;
    disp('>> [~code, code ~= -1, ~(code == -1)]')
    [~code, code ~= -1, ~(code == -1)]
    assert(isequal(ans,[0 1 1]))

    disp('【2.6.5　先取反还是先比较】')
    disp('>> temp = 79;')
    temp = 79;
    disp('>> [~temp, ~temp >= 80, ~(temp >= 80)]')
    [~temp, ~temp >= 80, ~(temp >= 80)]
    assert(isequal(ans,[0 0 1]))
    disp('>> temp = 80;')
    temp = 80;
    disp('>> [~temp, ~temp >= 80, ~(temp >= 80)]')
    [~temp, ~temp >= 80, ~(temp >= 80)]
    assert(isequal(ans,[0 0 0]))

    disp('【2.6.5　总开关能否管住过温报警】')
    disp('>> temp = 80; amps = 2; armed = false;')
    temp = 80; amps = 2; armed = false;
    disp('>> hot = temp >= 80; high = amps >= 3;')
    hot = temp >= 80; high = amps >= 3;
    disp('>> a = hot || high && armed;')
    a = hot || high && armed;
    disp('>> b = hot || (high && armed);')
    b = hot || (high && armed);
    disp('>> c = (hot || high) && armed;')
    c = (hot || high) && armed;
    disp('>> [a b c]')
    [a b c]
    assert(isequal(ans,[1 1 0]))

    disp('【2.6.5　仅电流达到门限时再试】')
    disp('>> temp = 79; amps = 3; armed = false;')
    temp = 79; amps = 3; armed = false;
    disp('>> hot = temp >= 80; high = amps >= 3;')
    hot = temp >= 80; high = amps >= 3;
    disp('>> a = hot || high && armed;')
    a = hot || high && armed;
    disp('>> c = (hot || high) && armed;')
    c = (hot || high) && armed;
    disp('>> [a c]')
    [a c]
    assert(isequal(ans,[0 0]))

    % 两个输入的四种组合都要验证，不能只看一个能区分分组的例子。
    cases = logical([0 0 0 0; 0 1 1 0; 1 0 1 0; 1 1 1 1]);
    for k = 1:size(cases,1)
        a = cases(k,1);
        b = cases(k,2);
        assert((a || b) == cases(k,3) && (a && b) == cases(k,4))
        assert(~(a || b) == (~a && ~b) && ~(a && b) == (~a || ~b))
        for armed = [false true]
            assert((a || b && armed) == (a || (b && armed)))
        end
    end
end

function guarded_index_check
    disp('【2.6.6　空包时两条语句都跳过首项】')
    disp('>> v = [];')
    v = [];
    disp('>> isempty(v)')
    isempty(v)
    disp('>> hit = ~isempty(v) && (v(1) >= 3)')
    hit = ~isempty(v) && (v(1) >= 3)
    disp('>> retry = isempty(v) || (v(1) < 3)')
    retry = isempty(v) || (v(1) < 3)
    assert(~hit && retry)

    disp('【2.6.6　先读首项再查非空，命中标志保留旧值】')
    disp('>> v = [];')
    v = [];
    disp('>> hit = true;')
    hit = true;
    disp('>> hit = (v(1) >= 3) && ~isempty(v)')
    try
        hit = (v(1) >= 3) && ~isempty(v)
        error('logic:ExpectedIndexError','先读取空包的首项应越界')
    catch err
        assert(strcmp(err.identifier,'MATLAB:badsubscript'))
        disp(err.message)
    end
    disp('>> hit')
    hit
    assert(islogical(hit) && hit)

    disp('【2.6.6　先读首项再查空包，重试标志保留旧值】')
    disp('>> v = [];')
    v = [];
    disp('>> retry = false;')
    retry = false;
    disp('>> retry = (v(1) < 3) || isempty(v)')
    try
        retry = (v(1) < 3) || isempty(v)
        error('logic:ExpectedIndexError','先读取空包的首项应越界')
    catch err
        assert(strcmp(err.identifier,'MATLAB:badsubscript'))
        disp(err.message)
    end
    disp('>> retry')
    retry
    assert(islogical(retry) && ~retry)

    disp('【2.6.6　没有旧值时失败的赋值不会创建变量】')
    disp('>> clear hit')
    clear hit
    disp('>> v = [];')
    v = [];
    disp('>> hit = (v(1) >= 3) && ~isempty(v)')
    try
        hit = (v(1) >= 3) && ~isempty(v)
        error('logic:ExpectedIndexError','先读取空包的首项应越界')
    catch err
        assert(strcmp(err.identifier,'MATLAB:badsubscript'))
        disp(err.message)
    end
    disp('>> exist(''hit'',''var'')')
    exist('hit','var')
    assert(ans == 0)

    disp('【2.6.6　首码为 3 时两条语句都读首项】')
    disp('>> v = [3 1];')
    v = [3 1];
    disp('>> isempty(v)')
    isempty(v)
    disp('>> hit = ~isempty(v) && (v(1) >= 3)')
    hit = ~isempty(v) && (v(1) >= 3)
    disp('>> retry = isempty(v) || (v(1) < 3)')
    retry = isempty(v) || (v(1) < 3)
    assert(hit && ~retry)

    disp('【2.6.6　赋值和分支中的短路与】')
    disp('>> v = [];')
    v = [];
    disp('>> hit = ~isempty(v) && (v(1) >= 3);')
    hit = ~isempty(v) && (v(1) >= 3);
    disp('>> lamp = false;')
    lamp = false;
    disp('>> if ~isempty(v) && (v(1) >= 3)')
    disp('>>     lamp = true;')
    disp('>> end')
    if ~isempty(v) && (v(1) >= 3)
        lamp = true;
    end
    disp('>> [hit lamp]')
    [hit lamp]
    assert(~hit && ~lamp)

end

function packet_action_check(root)
    disp('【2.6.7　读程序　改变开关后重算】')
    disp('>> v = [2 8]; armed = true;')
    v = [2 8]; armed = true;
    disp('>> risk = armed && (isempty(v) || v(1) < 3)')
    risk = armed && (isempty(v) || v(1) < 3)
    assert(risk)
    disp('>> armed = false;')
    armed = false;
    disp('>> risk = armed && (isempty(v) || v(1) < 3)')
    risk = armed && (isempty(v) || v(1) < 3)
    assert(~risk)

    disp('【2.6.7　改错　先查空包再读首码】')
    disp('>> v = [];')
    v = [];
    disp('>> retry = isempty(v) || (v(1) < 3)')
    retry = isempty(v) || (v(1) < 3)
    assert(retry)
    disp('>> v = [3 2];')
    v = [3 2];
    disp('>> retry = isempty(v) || (v(1) < 3)')
    retry = isempty(v) || (v(1) < 3)
    assert(~retry)

    packetScript = fullfile(root,'variables','examples','packet_action.m');
    blocked = []; accept = [];
    disp('【2.6.7　编程　未使能时禁止采样】')
    disp('>> enabled = false; ready = true;')
    enabled = false; ready = true;
    disp('>> v = [];')
    v = [];
    disp('>> packet_action')
    run(packetScript)
    assert(isequal([blocked retry accept],[1 0 0]))

    disp('【2.6.7　编程　空包、故障码、零和下限】')
    disp('>> enabled = true; ready = true;')
    enabled = true; ready = true;
    disp('>> v = []; packet_action')
    v = []; run(packetScript)
    assert(isequal([blocked retry accept],[0 1 0]))
    disp('>> v = -1; packet_action')
    v = -1; run(packetScript)
    assert(isequal([blocked retry accept],[0 1 0]))
    disp('>> v = 0; packet_action')
    v = 0; run(packetScript)
    assert(isequal([blocked retry accept],[0 1 0]))
    disp('>> v = [3 1]; packet_action')
    v = [3 1]; run(packetScript)
    assert(isequal([blocked retry accept],[0 0 1]))

    disp('【2.6.7　编程　上限、越界和未就绪】')
    disp('>> enabled = true; ready = true;')
    enabled = true; ready = true;
    disp('>> v = 255; packet_action')
    v = 255; run(packetScript)
    assert(isequal([blocked retry accept],[0 0 1]))
    disp('>> v = 256; packet_action')
    v = 256; run(packetScript)
    assert(isequal([blocked retry accept],[0 1 0]))
    disp('>> ready = false;')
    ready = false;
    disp('>> v = 3; packet_action')
    v = 3; run(packetScript)
    assert(isequal([blocked retry accept],[1 0 0]))

    % 清除 v 后重跑，连 isempty(v) 也不能求值。先设相反的旧状态。
    clear v
    enabled = false; ready = true;
    blocked = false; retry = true; accept = true;
    evalc('run(packetScript)');
    assert(isequal([blocked retry accept],[1 0 0]) && ~exist('v','var'))

    % 允许采样时覆盖下限两侧，再把同一对首尾码交换位置。
    enabled = true;
    for packet = {[2 3],[3 2],254}
        v = packet{1};
        evalc('run(packetScript)');
        assert(islogical([blocked retry accept]) && nnz([blocked retry accept]) == 1)
        assert(~blocked && retry == (v(1) == 2) && accept == ~retry)
    end
end

function review_logic
    format compact
    format short
    disp('【复习　只有温度达到阈值】')
    disp('>> temp = 80;')
    temp = 80;
    disp('>> amps = 2;')
    amps = 2;
    disp('>> hot = temp >= 80;')
    hot = temp >= 80;
    disp('>> high = amps >= 3;')
    high = amps >= 3;
    disp('>> alarm = hot | high')
    alarm = hot | high
    disp('>> both = hot & high')
    both = hot & high
    disp('>> quiet = ~alarm')
    quiet = ~alarm
    assert(hot && ~high && alarm && ~both && ~quiet)

    disp('【复习　两项同时达到阈值】')
    disp('>> temp = 80;')
    temp = 80;
    disp('>> amps = 3;')
    amps = 3;
    disp('>> hot = temp >= 80;')
    hot = temp >= 80;
    disp('>> high = amps >= 3;')
    high = amps >= 3;
    disp('>> alarm = hot | high')
    alarm = hot | high
    disp('>> both = hot & high')
    both = hot & high
    disp('>> one = xor(hot,high)')
    one = xor(hot,high)
    assert(hot && high && alarm && both && ~one)

    disp('【复习　只否定第一项，或否定整个条件】')
    disp('>> A = true;')
    A = true;
    disp('>> B = false;')
    B = false;
    disp('>> left = ~A & B')
    left = ~A & B
    disp('>> group = ~(A & B)')
    group = ~(A & B)
    disp('>> outside = ~A | ~B')
    outside = ~A | ~B
    assert(~left && group && outside == group)

    disp('【复习　先做与，还是先做或】')
    disp('>> A = true;')
    A = true;
    disp('>> B = false;')
    B = false;
    disp('>> C = false;')
    C = false;
    disp('>> plain = A | B & C')
    plain = A | B & C
    disp('>> first = A | (B & C)')
    first = A | (B & C)
    disp('>> other = (A | B) & C')
    other = (A | B) & C
    assert(plain && plain == first && ~other)

    disp('【复习　把连写不等式的第一步单列出来】')
    disp('>> x = [-1 0 255 300];')
    x = [-1 0 255 300];
    disp('>> lowerOK = 0 <= x')
    lowerOK = 0 <= x
    disp('>> chained = 0 <= x <= 255')
    chained = 0 <= x <= 255
    disp('>> inRange = (0 <= x) & (x <= 255)')
    inRange = (0 <= x) & (x <= 255)
    assert(isequal(lowerOK,[0 1 1 1]) && isequal(chained,lowerOK <= 255))
    assert(all(chained) && isequal(inRange,[0 1 1 0]))

    disp('【复习　逐项核对范围和整数条件】')
    disp('>> x = [-1 0 2.5 255 256];')
    x = [-1 0 2.5 255 256];
    disp('>> inRange = (x >= 0) & (x <= 255)')
    inRange = (x >= 0) & (x <= 255)
    disp('>> whole = x == fix(x)')
    whole = x == fix(x)
    disp('>> valid = inRange & whole')
    valid = inRange & whole
    assert(isequal(inRange,[0 1 1 1 0]) && isequal(whole,[1 1 0 1 1]))
    assert(islogical(valid) && isequal(valid,[0 1 0 1 0]))

    disp('【复习　至少一项符合和每项都符合】')
    disp('>> x = [-1 0 2.5 255 256];')
    x = [-1 0 2.5 255 256];
    disp('>> valid = (x >= 0) & (x <= 255) & (x == fix(x));')
    valid = (x >= 0) & (x <= 255) & (x == fix(x));
    disp('>> some = any(valid)')
    some = any(valid)
    disp('>> every = all(valid)')
    every = all(valid)
    disp('>> reject = any(~valid)')
    reject = any(~valid)
    assert(isscalar(some) && some && ~every && reject == ~every)

    disp('【复习　不同帧分别满足上下界】')
    disp('>> x = [-1 256];')
    x = [-1 256];
    disp('>> lo = x >= 0;')
    lo = x >= 0;
    disp('>> hi = x <= 255;')
    hi = x <= 255;
    disp('>> separate = any(lo) & any(hi)')
    separate = any(lo) & any(hi)
    disp('>> together = any(lo & hi)')
    together = any(lo & hi)
    assert(isequal(lo,[0 1]) && isequal(hi,[1 0]) && separate && ~together)

    disp('【复习　空包中用单个与号读取首项】')
    disp('>> v = [];')
    v = [];
    disp('>> hit = true;')
    hit = true;
    disp('>> hit = ~isempty(v) & (v(1) >= 3)')
    try
        hit = ~isempty(v) & (v(1) >= 3)
        error('logic:ExpectedIndexError','本例应在读取空包首项时报错')
    catch ME
        assert(strcmp(ME.identifier,'MATLAB:badsubscript'))
        disp(ME.message)
    end
    assert(isempty(v) && hit)

    disp('【复习　核对旧结果，再用单个或号读取首项】')
    disp('>> hit')
    hit
    disp('>> retry = isempty(v) | (v(1) < 3)')
    try
        retry = isempty(v) | (v(1) < 3)
        error('logic:ExpectedIndexError','本例应在读取空包首项时报错')
    catch ME
        assert(strcmp(ME.identifier,'MATLAB:badsubscript'))
        disp(ME.message)
    end
    assert(isempty(v) && hit)

    disp('【复习　空包时跳过右边的比较】')
    disp('>> v = [];')
    v = [];
    disp('>> isempty(v)')
    isempty(v)
    disp('>> hit = ~isempty(v) && (v(1) >= 3)')
    hit = ~isempty(v) && (v(1) >= 3)
    disp('>> retry = isempty(v) || (v(1) < 3)')
    retry = isempty(v) || (v(1) < 3)
    assert(~hit && retry)

    disp('【复习　收到数据时执行右边的比较】')
    disp('>> v = [3 1];')
    v = [3 1];
    disp('>> isempty(v)')
    isempty(v)
    disp('>> hit = ~isempty(v) && (v(1) >= 3)')
    hit = ~isempty(v) && (v(1) >= 3)
    disp('>> retry = isempty(v) || (v(1) < 3)')
    retry = isempty(v) || (v(1) < 3)
    assert(hit && ~retry)

    disp('【复习　把一排判断交给短路与】')
    disp('>> v = [3 1];')
    v = [3 1];
    disp('>> ok = (v >= 0) && (v <= 255)')
    try
        ok = (v >= 0) && (v <= 255)
        error('logic:ExpectedScalarError','本例应拒绝向量操作数')
    catch ME
        assert(contains(ME.message,'&&') && contains(ME.message,'||'))
        disp(ME.message)
    end
    assert(~isscalar(v >= 0))

    disp('【复习　先逐项判断，再检查整包】')
    disp('>> v = [3 1];')
    v = [3 1];
    disp('>> ok = (v >= 0) & (v <= 255)')
    ok = (v >= 0) & (v <= 255)
    disp('>> allOK = all(ok)')
    allOK = all(ok)
    assert(islogical(ok) && isequal(ok,[1 1]) && allOK)

end

function archive_check
    % 两个空目录模拟重开前后的不同位置。回到原目录后只清理本次的文件。
    original = pwd;
    savedDir = tempname;
    otherDir = fullfile(savedDir,'other');
    assert(mkdir(otherDir))
    cleanup = onCleanup(@() close_archive(original,savedDir,otherDir)); %#ok<NASGU>
    cd(savedDir)
    format short
    disp('【2.9.1　封存前核对类型、尺寸和名称】')
    disp('>> raw = [-1 0 3];')
    raw = [-1 0 3];
    disp('>> valid = (raw >= 0) & (raw <= 255) & (raw == fix(raw));')
    valid = (raw >= 0) & (raw <= 255) & (raw == fix(raw));
    disp('>> channel = "03";')
    channel = "03";
    disp('>> raw = int16(raw);')
    raw = int16(raw);
    disp('>> port = channel;')
    port = channel;
    disp('>> whos raw valid channel port')
    whos raw valid channel port
    assert(isa(raw,'int16') && isequal(raw,[-1 0 3]))
    assert(islogical(valid) && isequal(valid,[0 1 1]))
    assert(isstring(port) && isscalar(port) && port == "03" && port == channel)

    disp('【2.9.2　确认目标文件尚不存在】')
    disp('>> file = fullfile(pwd,''ruler03.mat'');')
    file = fullfile(pwd,'ruler03.mat');
    disp('>> isfile(file)')
    isfile(file)
    assert(~isfile(file) && strcmp(file,fullfile(savedDir,'ruler03.mat')))

    disp('【2.9.2　只保存原码、有效标志和通道】')
    disp('>> save(file,''raw'',''valid'',''port'')')
    save(file,'raw','valid','port')
    disp('>> isfile(file)')
    isfile(file)
    disp('>> whos(''-file'',file)')
    whos('-file',file)
    assert(isequal(sort(who('-file',file)),{'port';'raw';'valid'}))

    disp('【2.9.2　修改工作区原码，再查盘上的记录】')
    disp('>> raw = 99;')
    raw = 99;
    disp('>> whos raw')
    whos raw
    disp('>> whos(''-file'',file)')
    whos('-file',file)
    assert(isa(raw,'double') && raw == 99)

    % 实际重开由桌面实验验证，批处理在此移除上一组的输入。
    clear file raw valid port channel
    cd(otherDir)
    disp('【2.9.3　模拟重开，当前文件夹里还找不到记录】')
    disp('>> exist(''file'',''var'')')
    exist('file','var')
    disp('>> exist(''raw'',''var'')')
    exist('raw','var')
    disp('>> isfile(''ruler03.mat'')')
    isfile('ruler03.mat')
    assert(~exist('file','var') && ~exist('raw','var') && ~isfile('ruler03.mat'))

    cd(savedDir)
    disp('【2.9.3　回到保存目录，重新确定路径】')
    disp('>> file = fullfile(pwd,''ruler03.mat'');')
    file = fullfile(pwd,'ruler03.mat');
    disp('>> isfile(file)')
    isfile(file)
    assert(isfile(file) && strcmp(file,fullfile(savedDir,'ruler03.mat')))

    disp('【2.9.3　只读原码，保留工作区里的 99】')
    disp('>> whos(''-file'',file)')
    whos('-file',file)
    disp('>> raw = 99;')
    raw = 99;
    disp('>> rec = load(file,''raw'');')
    rec = load(file,'raw');
    disp('>> raw')
    raw
    disp('>> rec.raw')
    rec.raw
    assert(isequal(fieldnames(rec),{'raw'}) && isequal(rec.raw,[-1 0 3]))
    assert(isa(rec.raw,'int16') && isa(raw,'double') && raw == 99)

    disp('【2.9.3　查找没有读入的通道字段】')
    disp('>> rec.port')
    try
        rec.port
        error('archive:ExpectedMissingField','未读入这个字段，取值应失败')
    catch ME
        assert(strcmp(ME.identifier,'MATLAB:nonExistentField'))
        disp(ME.message)
    end
    assert(~isfield(rec,'port'))

    disp('【2.9.3　再次赋值后只剩通道字段】')
    disp('>> rec = load(file,''port'');')
    rec = load(file,'port');
    disp('>> rec.port')
    rec.port
    disp('>> rec.raw')
    try
        rec.raw
        error('archive:ExpectedMissingField','未读入这个字段，取值应失败')
    catch ME
        assert(strcmp(ME.identifier,'MATLAB:nonExistentField'))
        disp(ME.message)
    end
    assert(isequal(fieldnames(rec),{'port'}) && rec.port == "03")

    disp('【2.9.3　读回全部字段，核对原码和有效标志】')
    disp('>> rec = load(file);')
    rec = load(file);
    disp('>> rec.raw')
    rec.raw
    disp('>> rec.valid')
    rec.valid
    disp('>> rec.port')
    rec.port
    disp('>> raw')
    raw
    assert(isequal(rec.raw,[-1 0 3]) && raw == 99)
    assert(islogical(rec.valid) && isequal(rec.valid,[0 1 1]) && rec.port == "03")

    disp('【2.9.4　不接输出时覆盖同名原码】')
    disp('>> raw = 99;')
    raw = 99;
    disp('>> port = "09";')
    port = "09";
    disp('>> load(file,''raw'')')
    load(file,'raw')
    disp('>> raw')
    raw
    disp('>> port')
    port
    disp('>> whos raw')
    whos raw
    assert(isa(raw,'int16') && isequal(raw,rec.raw) && port == "09")

    disp('【2.9.4　清除指定变量后从文件恢复三项】')
    disp('>> clear raw valid port')
    clear raw valid port
    disp('>> isfile(file)')
    isfile(file)
    disp('>> load(file,''raw'',''valid'',''port'')')
    load(file,'raw','valid','port')
    disp('>> whos raw valid port')
    whos raw valid port
    disp('>> port')
    port
    assert(isa(raw,'int16') && isequal(raw,rec.raw))
    assert(islogical(valid) && isequal(valid,rec.valid))
    assert(isstring(port) && isscalar(port) && port == "03")

    disp('【2.9.5　从完全相同的两份临时记录开始】')
    disp('>> raw = int16([-1 0 3]);')
    raw = int16([-1 0 3]);
    disp('>> valid = (raw >= 0) & (raw <= 255);')
    valid = (raw >= 0) & (raw <= 255);
    disp('>> a = [tempname ''.mat''];')
    a = [tempname '.mat'];
    disp('>> b = [tempname ''.mat''];')
    b = [tempname '.mat'];
    disp('>> save(a,''raw'',''valid'')')
    save(a,'raw','valid')
    clean_a = onCleanup(@() delete(a)); %#ok<NASGU>
    disp('>> save(b,''raw'',''valid'')')
    save(b,'raw','valid')
    clean_b = onCleanup(@() delete(b)); %#ok<NASGU>
    disp('>> whos(''-file'',a)')
    whos('-file',a)
    disp('>> whos(''-file'',b)')
    whos('-file',b)
    assert(~strcmp(a,b) && isequal(load(a),load(b)))

    disp('【2.9.5　重写第一份，给第二份追加通道】')
    disp('>> port = "03";')
    port = "03";
    disp('>> save(a,''port'')')
    save(a,'port')
    disp('>> save(b,''port'',''-append'')')
    save(b,'port','-append')
    disp('>> whos(''-file'',a)')
    whos('-file',a)
    disp('>> whos(''-file'',b)')
    whos('-file',b)
    onlyPort = load(a);
    assert(isequal(fieldnames(onlyPort),{'port'}) && onlyPort.port == "03")
    assert(isequal(load(b),rec))

    disp('【2.9.6　只更新原码，检查留下的两个变量】')
    disp('>> raw = int16([4 -1 0]);')
    raw = int16([4 -1 0]);
    disp('>> save(b,''raw'',''-append'')')
    save(b,'raw','-append')
    disp('>> snap = load(b);')
    snap = load(b);
    disp('>> snap.raw')
    snap.raw
    disp('>> snap.valid')
    snap.valid
    disp('>> snap.port')
    snap.port
    assert(isa(snap.raw,'int16') && isequal(snap.raw,[4 -1 0]))
    assert(isequal(snap.valid,[0 1 1]) && snap.port == "03")

    disp('【2.9.6　有效项总数相同，位置不同】')
    disp('>> again = (snap.raw >= 0) & (snap.raw <= 255)')
    again = (snap.raw >= 0) & (snap.raw <= 255)
    disp('>> differs = snap.valid ~= again')
    differs = snap.valid ~= again
    disp('>> consistent = all(snap.valid == again)')
    consistent = all(snap.valid == again)
    assert(isequal(again,[1 0 1]) && sum(again) == sum(snap.valid))
    assert(isequal(differs,[1 1 0]) && ~consistent)

    disp('【2.9.6　把一致的三项另存为新文件】')
    disp('>> raw = snap.raw;')
    raw = snap.raw;
    disp('>> valid = again;')
    valid = again;
    disp('>> port = snap.port;')
    port = snap.port;
    disp('>> c = [tempname ''.mat''];')
    c = [tempname '.mat'];
    disp('>> save(c,''raw'',''valid'',''port'')')
    save(c,'raw','valid','port')
    clean_c = onCleanup(@() delete(c)); %#ok<NASGU>
    disp('>> fixed = load(c);')
    fixed = load(c);
    disp('>> fixed.raw')
    fixed.raw
    disp('>> fixed.valid')
    fixed.valid
    disp('>> fixed.port')
    fixed.port
    assert(isequal(fixed.raw,[4 -1 0]) && isequal(fixed.valid,[1 0 1]))
    assert(fixed.port == "03" && isequal(load(b),snap))

    disp('【2.9.7　读程序，旧字段和更新后的文件】')
    disp('>> f = [tempname ''.mat''];')
    f = [tempname '.mat'];
    disp('>> raw = int16([0 6 -1]);')
    raw = int16([0 6 -1]);
    disp('>> port = "05";')
    port = "05";
    disp('>> save(f,''raw'',''port'')')
    save(f,'raw','port')
    clean_f = onCleanup(@() delete(f)); %#ok<NASGU>
    disp('>> raw = 12;')
    raw = 12;
    disp('>> old = load(f,''raw'');')
    old = load(f,'raw');
    disp('>> save(f,''raw'',''-append'')')
    save(f,'raw','-append')
    disp('>> latest = load(f);')
    latest = load(f);
    disp('>> old.raw')
    old.raw
    disp('>> latest.raw')
    latest.raw
    disp('>> latest.port')
    latest.port
    disp('>> whos raw')
    whos raw
    assert(isequal(fieldnames(old),{'raw'}) && isa(old.raw,'int16'))
    assert(isequal(old.raw,[0 6 -1]) && isa(latest.raw,'double') && latest.raw == 12)
    assert(latest.port == "05" && raw == 12)

    disp('【2.9.8　写程序，保留新值并读回三项】')
    disp('>> dst = [tempname ''.mat''];')
    dst = [tempname '.mat'];
    disp('>> raw = int16([8 0 -1]);')
    raw = int16([8 0 -1]);
    disp('>> valid = (raw >= 0) & (raw <= 255);')
    valid = (raw >= 0) & (raw <= 255);
    disp('>> port = "08";')
    port = "08";
    disp('>> save(dst,''raw'',''valid'',''port'')')
    save(dst,'raw','valid','port')
    clean_dst = onCleanup(@() delete(dst)); %#ok<NASGU>
    disp('>> raw = 99;')
    raw = 99;
    disp('>> r = load(dst);')
    r = load(dst);
    disp('>> raw')
    raw
    disp('>> r.raw')
    r.raw
    disp('>> r.valid')
    r.valid
    disp('>> r.port')
    r.port
    assert(isa(raw,'double') && raw == 99 && isa(r.raw,'int16'))
    assert(isequal(r.raw,[8 0 -1]) && islogical(r.valid) && isequal(r.valid,[1 1 0]))
    assert(isstring(r.port) && isscalar(r.port) && r.port == "08")

    disp('【2.9.8　核对盘上类型、尺寸和三个值】')
    disp('>> whos(''-file'',dst)')
    whos('-file',dst)
    disp('>> flags = (r.raw >= 0) & (r.raw <= 255);')
    flags = (r.raw >= 0) & (r.raw <= 255);
    disp('>> all(flags == r.valid)')
    all(flags == r.valid)
    disp('>> all(r.raw == int16([8 0 -1]))')
    all(r.raw == int16([8 0 -1]))
    disp('>> r.port == "08"')
    r.port == "08"
    assert(isequal(flags,r.valid) && all(r.raw == int16([8 0 -1])) && r.port == "08")
end

function close_archive(original,savedDir,otherDir)
    cd(original)
    file = fullfile(savedDir,'ruler03.mat');
    if isfile(file)
        delete(file)
    end
    rmdir(otherDir)
    rmdir(savedDir)
end

function chapter_end_check
    format short
    disp('【章末 R1　更新输入与重算结果】')
    disp('>> n = 3;')
    n = 3;
    disp('>> y = 2*n;')
    y = 2*n;
    disp('>> n = n+1;')
    n = n+1;
    disp('>> n')
    n
    disp('>> y')
    y
    assert(n == 4 && y == 6)
    disp('>> y = 2*n')
    y = 2*n
    assert(isa(y,'double') && n == 4 && y == 8)

    disp('【章末 R2　尺寸向量和它自己的尺寸】')
    disp('>> x = [7 8 9];')
    x = [7 8 9];
    disp('>> s = size(x)')
    s = size(x)
    disp('>> size(s)')
    size(s)
    disp('>> [rows,cols] = size(x)')
    [rows,cols] = size(x)
    assert(isequal(s,[1 3]) && isequal(size(s),[1 2]))
    assert(isscalar(rows) && isscalar(cols) && rows == 1 && cols == 3)

    disp('【章末 R3　负半整数的转换和截断】')
    disp('>> x = -2.5;')
    x = -2.5;
    disp('>> a = double(int16(x))')
    a = double(int16(x))
    disp('>> b = fix(x)')
    b = fix(x)
    disp('>> x == fix(x)')
    x == fix(x)
    disp('>> a == fix(a)')
    a == fix(a)
    assert(isa(a,'double') && a == -3 && b == -2)
    assert(x ~= fix(x) && a == fix(a))

    disp('【章末 R4　保留通道名，分别读取编码和数值】')
    disp('>> tag = ''09'';')
    tag = '09';
    disp('>> codes = double(tag)')
    codes = double(tag)
    disp('>> reading = str2double(tag)')
    reading = str2double(tag)
    disp('>> tag')
    tag
    disp('>> size(codes)')
    size(codes)
    disp('>> size(reading)')
    size(reading)
    assert(ischar(tag) && isequal(tag,'09'))
    assert(isa(codes,'double') && isequal(codes,[48 57]))
    assert(isa(reading,'double') && isscalar(reading) && reading == 9)

    disp('【章末 R5　首帧无效，第二帧有效】')
    disp('>> raw = [-1 0];')
    raw = [-1 0];
    disp('>> ok = (raw >= 0) & (raw <= 255)')
    ok = (raw >= 0) & (raw <= 255)
    disp('>> firstOK = ~isempty(raw) && ok(1)')
    firstOK = ~isempty(raw) && ok(1)
    disp('>> someOK = ~isempty(raw) && any(ok)')
    someOK = ~isempty(raw) && any(ok)
    assert(islogical(ok) && isequal(ok,[0 1]) && ~firstOK && someOK)

    disp('【章末 R5　空包时两处判断都短路】')
    disp('>> raw = [];')
    raw = [];
    disp('>> ok = (raw >= 0) & (raw <= 255);')
    ok = (raw >= 0) & (raw <= 255);
    disp('>> firstOK = ~isempty(raw) && ok(1)')
    firstOK = ~isempty(raw) && ok(1)
    disp('>> someOK = ~isempty(raw) && any(ok)')
    someOK = ~isempty(raw) && any(ok)
    assert(islogical(ok) && isempty(ok) && ~firstOK && ~someOK)

    disp('【章末 R5　换成单个与号后访问空数组】')
    disp('>> raw = [];')
    raw = [];
    disp('>> ok = (raw >= 0) & (raw <= 255);')
    ok = (raw >= 0) & (raw <= 255);
    disp('>> firstOK = true;')
    firstOK = true;
    disp('>> firstOK = ~isempty(raw) & ok(1)')
    try
        firstOK = ~isempty(raw) & ok(1)
        error('chapterEnd:ExpectedIndexError','本例应在读取空包首项时报错')
    catch ME
        assert(strcmp(ME.identifier,'MATLAB:badsubscript'))
        disp(ME.message)
    end
    assert(isempty(ok) && firstOK)

    disp('【章末 R5　核对旧值，恢复短路判断】')
    disp('>> firstOK')
    firstOK
    disp('>> firstOK = ~isempty(raw) && ok(1)')
    firstOK = ~isempty(raw) && ok(1)
    assert(islogical(firstOK) && ~firstOK)

    disp('【章末 P1　码值 2 能看出半毫米差异】')
    disp('>> raw = int16(2);')
    raw = int16(2);
    disp('>> num = 5*raw-1')
    num = 5*raw-1
    disp('>> q = num/2')
    q = num/2
    disp('>> late = double(q)')
    late = double(q)
    disp('>> early = (5*double(raw)-1)/2')
    early = (5*double(raw)-1)/2
    assert(isa(num,'int16') && num == 9 && isa(q,'int16') && q == 5)
    assert(isa(late,'double') && late == 5 && isa(early,'double') && early == 4.5)

    disp('【章末 P1　码值 3 掩盖了取整】')
    disp('>> raw = int16(3);')
    raw = int16(3);
    disp('>> num = 5*raw-1')
    num = 5*raw-1
    disp('>> q = num/2')
    q = num/2
    disp('>> late = double(q)')
    late = double(q)
    disp('>> early = (5*double(raw)-1)/2')
    early = (5*double(raw)-1)/2
    assert(isa(num,'int16') && num == 14 && isa(q,'int16') && q == 7)
    assert(late == 7 && early == 7)

    disp('【章末 P2　并列最远，只有第三帧越界】')
    disp('>> u = [1 -4 4 -2];')
    u = [1 -4 4 -2];
    disp('>> [peak,k] = max(abs(u))')
    [peak,k] = max(abs(u))
    disp('>> atPeak = u(k)')
    atPeak = u(k)
    disp('>> outside = (u < -4) | (u > 3)')
    outside = (u < -4) | (u > 3)
    disp('>> alarm = any(outside)')
    alarm = any(outside)
    assert(peak == 4 && k == 2 && atPeak == -4)
    assert(islogical(outside) && isequal(outside,[0 0 1 0]) && alarm)

    disp('【章末 P2　只把第三帧改到右边界】')
    disp('>> u = [1 -4 3 -2];')
    u = [1 -4 3 -2];
    disp('>> [peak,k] = max(abs(u))')
    [peak,k] = max(abs(u))
    disp('>> atPeak = u(k)')
    atPeak = u(k)
    disp('>> outside = (u < -4) | (u > 3)')
    outside = (u < -4) | (u > 3)
    disp('>> alarm = any(outside)')
    alarm = any(outside)
    assert(peak == 4 && k == 2 && atPeak == -4)
    assert(isequal(outside,[0 0 0 0]) && ~alarm)

    disp('【章末 P3　按原值判定，保存通道和五帧记录】')
    disp('>> port = "07";')
    port = "07";
    disp('>> raw = [-1 0 2.5 255 256];')
    raw = [-1 0 2.5 255 256];
    disp('>> ok = (raw >= 0) & (raw <= 255) & (raw == fix(raw))')
    ok = (raw >= 0) & (raw <= 255) & (raw == fix(raw))
    disp('>> file = [tempname ''.mat''];')
    file = [tempname '.mat'];
    disp('>> save(file,''port'',''raw'',''ok'')')
    save(file,'port','raw','ok')
    cleanFile = onCleanup(@() delete(file)); %#ok<NASGU>
    disp('>> whos(''-file'',file)')
    whos('-file',file)
    assert(isequal(sort(who('-file',file)),{'ok';'port';'raw'}))

    disp('【章末 P3　读回记录，保留工作区的新值】')
    disp('>> raw = 99;')
    raw = 99;
    disp('>> r = load(file);')
    r = load(file);
    disp('>> raw')
    raw
    disp('>> r.port')
    r.port
    disp('>> r.raw')
    r.raw
    disp('>> r.ok')
    r.ok
    assert(isa(raw,'double') && raw == 99 && isa(r.raw,'double'))
    assert(isstring(r.port) && isscalar(r.port) && r.port == "07")
    assert(isequal(r.raw,[-1 0 2.5 255 256]))
    assert(islogical(r.ok) && isequal(r.ok,[0 1 0 1 0]))

    disp('【章末 P3　核对原值、标志和通道】')
    disp('>> again = (r.raw >= 0) & (r.raw <= 255) & (r.raw == fix(r.raw));')
    again = (r.raw >= 0) & (r.raw <= 255) & (r.raw == fix(r.raw));
    disp('>> all(r.raw == [-1 0 2.5 255 256])')
    all(r.raw == [-1 0 2.5 255 256])
    disp('>> all(r.ok == again)')
    all(r.ok == again)
    disp('>> r.port == "07"')
    r.port == "07"
    assert(isequal(again,r.ok))

    disp('【章末 P3　先转成字节会错判哪几帧】')
    disp('>> byte = uint8(r.raw)')
    byte = uint8(r.raw)
    disp('>> x = double(byte);')
    x = double(byte);
    disp('>> after = (x >= 0) & (x <= 255) & (x == fix(x))')
    after = (x >= 0) & (x <= 255) & (x == fix(x))
    disp('>> lost = after ~= r.ok')
    lost = after ~= r.ok
    assert(isa(byte,'uint8') && isequal(byte,[0 0 3 255 255]))
    assert(islogical(after) && isequal(after,[1 1 1 1 1]))
    assert(islogical(lost) && isequal(lost,[1 0 1 0 1]))
end

function type_check(root)
    assignment_check(root)
    scalar_check
    calls_check(root)
    precision_check(root)
    logic_check(root)
    archive_check
    chapter_end_check
    % 独立运行章末解答，课内复算脚本不会提前显示练习结果。
    practice = run_lab(fullfile(root,'variables','examples','p02_practice.m'));
    assert(contains(practice,'P02_PRACTICE_OK'))
    disp('【章末编程练习　从头运行三题】')
    disp('>> p02_practice')
    disp(practice)
    % 旧讲义仍链接本章日志，原例按原变量名另行复算。
    disp('【复习　直线的一个点，修改 x 前后比较 y】')
    disp('>> x = 2; y = 2*x + 1, size(y), class(y)')
    x = 2;
    y = 2*x + 1
    size(y)
    class(y)
    assert(y==5 && isa(y,'double') && isscalar(y))
    disp('>> x = 3; y, y = 2*x + 1')
    x = 3;
    y
    assert(y==5)
    y = 2*x + 1
    assert(y==7)
    disp('【赋值先读旧值，改变输入后重算位移】')
    disp('>> x = 2; x = x + 1')
    x = 2; x = x + 1
    assert(x==3 && isvarname('offset_mm') && ~isvarname('2nd'))
    disp('>> rawCode = 3; offset_mm = (3*rawCode-3)/2; rawCode = 1; offset_mm')
    rawCode = 3; offset_mm = (3*rawCode-3)/2; rawCode = 1;
    offset_mm
    assert(offset_mm==3)
    disp('>> offset_mm = (3*rawCode-3)/2')
    offset_mm = (3*rawCode-3)/2
    assert(offset_mm==0)

    disp('【故障码和有效零能否区分】')
    disp('>> decoded = [-1 0]; asByte = uint8(decoded), asSigned = int16(decoded), recovered = double(asByte)')
    decoded = [-1 0];
    asByte = uint8(decoded)
    asSigned = int16(decoded)
    recovered = double(asByte)
    assert(isequal(recovered,[0 0]) && isequal(double(asSigned),decoded))
    disp('>> int16([-2.5 2.5])')
    int16([-2.5 2.5])
    assert(isequal(double(ans),[-3 3]))
    disp('【先转换还是先加一】')
    disp('>> uint8([-1 0 2.4 2.5 255 256])')
    uint8([-1 0 2.4 2.5 255 256])
    assert(isequal(double(ans),[0 0 2 3 255 255]))
    for x = uint8([254 255])
        fprintf('>> x = uint8(%d); a = x+1; class(a), [double(a) double(x)+1]\n',x)
        a = x+1;
        class(a)
        [double(a) double(x)+1]
        assert(isa(a,'uint8') && double(a)==255)
    end
    assert(double(x)+1==256)
    disp('【两个 uint8 相加，比较转换前后的饱和结果】')
    disp('>> a = uint8(254); double(a + uint8(2)), double(a) + 2')
    a = uint8(254);
    double(a + uint8(2))
    assert(isa(a+uint8(2),'uint8') && ans==255)
    double(a) + 2
    assert(ans==256)
    disp('【拆开整数算式，找出第一次丢失小数的步骤】')
    disp('>> rawCode = int16(2); product = 3*rawCode; top = product-3; q = top/2;')
    rawCode = int16(2); product = 3*rawCode; top = product-3; q = top/2;
    disp('>> [product top q], [double(q) double(top)/2]')
    [product top q]
    [double(q) double(top)/2]
    assert(isa(product,'int16') && isa(top,'int16') && isa(q,'int16'))
    assert(isequal(double([product top q]),[6 3 2]) && double(top)/2==1.5)
    disp('【同一个码值，两种计算顺序，单位 mm】')
    disp('>> rawCode = int16(2); uEarly = double((3*rawCode-3)/2)')
    rawCode = int16(2);
    uEarly = double((3*rawCode-3)/2)
    disp('>> x = double(rawCode); uRef = (3*x-3)/2')
    x = double(rawCode);
    uRef = (3*x-3)/2
    assert(uEarly==2 && uRef==1.5)

    disp('【范围和整数条件逐项合并】')
    disp('>> decoded = [-1 0 2.5 255 256]; inRange = (decoded >= 0) & (decoded <= 255)')
    decoded = [-1 0 2.5 255 256];
    inRange = (decoded >= 0) & (decoded <= 255)
    disp('>> fix(decoded), whole = decoded == fix(decoded), valid = inRange & whole, class(valid)')
    fix(decoded)
    whole = decoded == fix(decoded)
    valid = inRange & whole
    class(valid)
    assert(islogical(valid) && isequal(valid,logical([0 1 0 1 0])))
    assert(isequal((decoded<0) | (decoded>255),logical([1 0 0 0 1])))
    assert(isequal(decoded~=-1,logical([0 1 1 1 1])))
    disp('【标签的元素数、字符数和十进制读数】')
    disp('>> portChars = ''03''; portName = "03"; size(portChars), size(portName), strlength(portName)')
    portChars = '03'; portName = "03";
    size(portChars)
    size(portName)
    strlength(portName)
    assert(isequal(size(portChars),[1 2]) && isscalar(portName) && strlength(portName)==2)
    disp('>> double(portChars), str2double(portName), str2double("ERR")')
    double(portChars)
    str2double(portName)
    str2double("ERR")
    assert(isequal(double(portChars),[48 51]) && str2double(portName)==3 && isnan(ans))

    disp('【显示相同不能确定偏差，分别对照两个双精度参考值】')
    disp('>> ref = 0.1; device = single(ref); d = abs(double(device)-ref), d <= 1e-9')
    ref = 0.1; device = single(ref);
    d = abs(double(device)-ref)
    d <= 1e-9
    assert(d>1e-9 && d<2e-9)
    disp('>> ref = double(single(0.1)); abs(double(single(ref))-ref)')
    ref = double(single(0.1));
    abs(double(single(ref))-ref)
    assert(ans==0)
    disp('【复数阻抗的模与相角，单位 Ω、度】')
    disp('>> Z = complex(3,4); [abs(Z) rad2deg(angle(Z))]')
    Z = complex(3,4);
    [abs(Z) rad2deg(angle(Z))]
    assert(abs(Z)==5 && abs(rad2deg(angle(Z))-53.1301)<1e-4)
    disp('>> Z = complex(3,-4); [real(Z) imag(Z) abs(Z) rad2deg(angle(Z))]')
    Z = complex(3,-4);
    [real(Z) imag(Z) abs(Z) rad2deg(angle(Z))]
    assert(Z==3-4*1i && abs(Z)==5 && abs(rad2deg(angle(Z))+53.1301)<1e-4)
    disp('【毫秒计数器，先转单精度会丢掉相邻的一格】')
    disp('>> tick0 = 16777216; tick1 = tick0+1;')
    disp('>> before_ms = tick1-tick0, after_ms = single(tick1)-single(tick0)')
    tick0 = 16777216;
    tick1 = tick0+1;
    before_ms = tick1-tick0
    after_ms = single(tick1)-single(tick0)
    disp('>> small_ms = single(tick1-tick0)')
    small_ms = single(tick1-tick0)
    assert(before_ms==1 && after_ms==0 && small_ms==1)
    assert(double(single(tick1))==tick0)

    disp('【逻辑量、通道名与 MAT 文件，mat 指向本次临时文件】')
    disp('>> rawCode = int16([-1 0 3]); valid = (rawCode >= 0) & (rawCode <= 255); portName = "03";')
    rawCode = int16([-1 0 3]);
    valid = (rawCode >= 0) & (rawCode <= 255);
    portName = "03";
    disp(">> mat = [tempname '.mat']; save(mat,'rawCode','valid','portName')")
    mat = [tempname '.mat'];
    save(mat,'rawCode','valid','portName')
    cleanup = onCleanup(@() delete(mat)); %#ok<NASGU>
    disp('>> rawCode = 99; rec = load(mat); rawCode, rec.rawCode, rec.valid, rec.portName')
    rawCode = 99;
    rec = load(mat);
    rawCode
    rec.rawCode
    rec.valid
    rec.portName
    assert(rawCode==99 && isequal(rec.rawCode,int16([-1 0 3])) && rec.portName=="03")
    assert(isequal(rec.valid,logical([0 1 1])))

    disp('【练习，仍用临时 MAT 文件，先查通道 07 的原值再转类型】')
    disp('>> portName = "07"; raw = [-1 0 255 256]; ok = (raw >= 0) & (raw <= 255) & (raw == fix(raw));')
    portName = "07"; raw = [-1 0 255 256];
    ok = (raw >= 0) & (raw <= 255) & (raw == fix(raw));
    disp(">> save(mat,'portName','raw','ok'); r = load(mat); r.portName, r.raw, r.ok, uint8(raw)")
    save(mat,'portName','raw','ok')
    r = load(mat);
    r.portName
    r.raw
    r.ok
    uint8(raw)
    assert(r.portName=="07" && isequal(r.raw,raw) && isequal(r.ok,logical([0 1 1 0])))
    assert(isequal(double(uint8(raw)),[0 0 255 255]))
end

function pin_distance_check
    format short
    format compact
    disp('【3.1.1　用码值求定位销到基准点的距离】')
    disp('>> x = 3;')
    x = 3;
    disp('>> h = 4;')
    h = 4;
    disp('>> u = (3*x-3)/2')
    u = (3*x-3)/2
    disp('>> d = sqrt(u^2+h^2)')
    d = sqrt(u^2+h^2)
    assert(u == 3 && d == 5)

    disp('【3.1.2　码值为 3，两种写法都得到 5】')
    disp('>> x = 3;')
    x = 3;
    disp('>> h = 4;')
    h = 4;
    disp('>> u = (3*x-3)/2;')
    u = (3*x-3)/2;
    disp('>> d = sqrt(u^2+h^2)')
    d = sqrt(u^2+h^2)
    disp('>> guess = sqrt(x^2+h^2)')
    guess = sqrt(x^2+h^2)
    assert(u == x && d == 5 && guess == 5)

    disp('【3.1.2　码值为 1，销尖在基准点正上方】')
    disp('>> x = 1;')
    x = 1;
    disp('>> h = 4;')
    h = 4;
    disp('>> u = (3*x-3)/2')
    u = (3*x-3)/2
    disp('>> d = sqrt(u^2+h^2)')
    d = sqrt(u^2+h^2)
    disp('>> guess = sqrt(x^2+h^2)')
    guess = sqrt(x^2+h^2)
    assert(u == 0 && d == 4 && guess == sqrt(17))

    disp('【3.1.3　把分子和根号内的和分别存下来】')
    disp('>> x = 3;')
    x = 3;
    disp('>> h = 4;')
    h = 4;
    disp('>> top = 3*x-3')
    top = 3*x-3
    disp('>> u = top/2')
    u = top/2
    disp('>> inside = u^2+h^2')
    inside = u^2+h^2
    disp('>> d = sqrt(inside)')
    d = sqrt(inside)
    assert(isequal([top u inside d],[6 3 25 5]))

    disp('【3.1.3　只把高度改为零】')
    disp('>> h = 0;')
    h = 0;
    disp('>> inside = u^2+h^2')
    inside = u^2+h^2
    disp('>> d = sqrt(inside)')
    d = sqrt(inside)
    assert(u == 3 && inside == 9 && d == 3)

    disp('【3.1.4　输入改变，位移仍是旧值】')
    disp('>> x = 3;')
    x = 3;
    disp('>> h = 4;')
    h = 4;
    disp('>> u = (3*x-3)/2;')
    u = (3*x-3)/2;
    disp('>> x = 1;')
    x = 1;
    disp('>> u')
    u
    disp('>> d = sqrt(u^2+h^2)')
    d = sqrt(u^2+h^2)
    assert(x == 1 && u == 3 && d == 5)

    disp('【3.1.4　先重算位移，再重算距离】')
    disp('>> u = (3*x-3)/2')
    u = (3*x-3)/2
    disp('>> d = sqrt(u^2+h^2)')
    d = sqrt(u^2+h^2)
    assert(u == 0 && d == 4)

    disp('【3.2.1　分数线和根号各管到哪里】')
    disp('>> x = 3;')
    x = 3;
    disp('>> wrong = 3*x-3/2')
    wrong = 3*x-3/2
    disp('>> u = (3*x-3)/2')
    u = (3*x-3)/2
    disp('>> d = sqrt(u^2+16)')
    d = sqrt(u^2+16)
    disp('>> outside = sqrt(u^2)+16')
    outside = sqrt(u^2)+16
    assert(isequal([wrong u d outside],[7.5 3 5 19]))

    disp('【3.2.1　合成一行，检查平方的范围】')
    disp('>> x = 3;')
    x = 3;
    disp('>> h = 4;')
    h = 4;
    disp('>> u = (3*x-3)/2;')
    u = (3*x-3)/2;
    disp('>> d = sqrt(u^2+h^2)')
    d = sqrt(u^2+h^2)
    disp('>> direct = sqrt(((3*x-3)/2)^2+h^2)')
    direct = sqrt(((3*x-3)/2)^2+h^2)
    disp('>> part = sqrt((3*x-3)/2^2+h^2)')
    part = sqrt((3*x-3)/2^2+h^2)
    assert(u == 3 && d == 5 && direct == d && part == sqrt(17.5))

    disp('【3.2.2　负数的平方和平方后的负号】')
    disp('>> x = 0;')
    x = 0;
    disp('>> u = (3*x-3)/2')
    u = (3*x-3)/2
    assert(u == -1.5)
    disp('>> u^2')
    u^2
    assert(ans == 2.25)
    disp('>> -1.5^2')
    -1.5^2
    assert(ans == -2.25)
    disp('>> (-1.5)^2')
    (-1.5)^2
    assert(ans == 2.25)
    disp('>> sqrt(u^2)')
    sqrt(u^2)
    assert(ans == 1.5)

    disp('【3.2.3　下标、分组和函数调用】')
    disp('>> v = [2 4 8];')
    v = [2 4 8];
    disp('>> k = 2;')
    k = 2;
    disp('>> v(k+1)')
    v(k+1)
    assert(ans == 8)
    disp('>> v*(k+1)')
    v*(k+1)
    assert(isequal(ans,[6 12 24]))
    disp('>> sqrt(k+2)')
    sqrt(k+2)
    assert(ans == 2)

    disp('【3.2.3　把标量当作数组取第 3 项】')
    disp('>> a = 3;')
    a = 3;
    disp('>> k = 2;')
    k = 2;
    disp('>> p = a(k+1)')
    try
        p = a(k+1)
        error('pin_distance:MissingError','标量 a 不应有第 3 项')
    catch ME
        assert(strcmp(ME.identifier,'MATLAB:badsubscript'))
        disp(ME.message)
    end

    disp('【3.2.3　补上乘号再算一次】')
    disp('>> p = a*(k+1)')
    p = a*(k+1)
    assert(p == 9)

    disp('【3.2.4　练习 1，第一项为零】')
    disp('>> a = 0;')
    a = 0;
    disp('>> b = 6;')
    b = 6;
    disp('>> r = sqrt((a^2+b^2)/2)')
    r = sqrt((a^2+b^2)/2)
    disp('>> s = sqrt(a^2+b^2/2)')
    s = sqrt(a^2+b^2/2)
    assert(r == sqrt(18) && s == r)

    disp('【3.2.4　练习 1，对调两个输入】')
    disp('>> a = 6;')
    a = 6;
    disp('>> b = 0;')
    b = 0;
    disp('>> r = sqrt((a^2+b^2)/2)')
    r = sqrt((a^2+b^2)/2)
    disp('>> s = sqrt(a^2+b^2/2)')
    s = sqrt(a^2+b^2/2)
    assert(r == sqrt(18) && s == 6)

    disp('【3.2.4　练习 2，基准点右移后量距离】')
    disp('>> x = 0;')
    x = 0;
    disp('>> h = 4;')
    h = 4;
    disp('>> a = 1.5;')
    a = 1.5;
    disp('>> u = (3*x-3)/2')
    u = (3*x-3)/2
    disp('>> dx = u-a')
    dx = u-a
    disp('>> d = sqrt(dx^2+h^2)')
    d = sqrt(dx^2+h^2)
    disp('>> direct = sqrt(((3*x-3)/2-a)^2+h^2)')
    direct = sqrt(((3*x-3)/2-a)^2+h^2)
    assert(u == -1.5 && dx == -3 && d == 5 && direct == d)

    disp('【3.2.4　练习 2，定位销移到另一侧】')
    disp('>> x = 4;')
    x = 4;
    disp('>> h = 4;')
    h = 4;
    disp('>> a = 1.5;')
    a = 1.5;
    disp('>> u = (3*x-3)/2')
    u = (3*x-3)/2
    disp('>> dx = u-a')
    dx = u-a
    disp('>> d = sqrt(dx^2+h^2)')
    d = sqrt(dx^2+h^2)
    disp('>> direct = sqrt(((3*x-3)/2-a)^2+h^2)')
    direct = sqrt(((3*x-3)/2-a)^2+h^2)
    assert(u == 4.5 && dx == 3 && d == 5 && direct == d)
end

function builtin_function_check
    format short
    format compact
    % 只核对这些固定输入，用完整精度的结果做绝对误差检查。
    tol = 1e-10;

    disp('【3.3.1　先分步求值，再把两次调用写在一起】')
    disp('>> x = 1;')
    x = 1;
    disp('>> difference = x-5')
    difference = x-5
    disp('>> magnitude = abs(difference)')
    magnitude = abs(difference)
    disp('>> answer = sqrt(magnitude)')
    answer = sqrt(magnitude)
    disp('>> together = sqrt(abs(x-5))')
    together = sqrt(abs(x-5))
    assert(difference == -4 && magnitude == 4 && answer == 2 && together == answer)

    disp('【3.3.1　先开平方再求绝对值，检查中间结果】')
    disp('>> x = 1;')
    x = 1;
    disp('>> inner = sqrt(x-5)')
    inner = sqrt(x-5)
    disp('>> reversed = abs(inner)')
    reversed = abs(inner)
    disp('>> together = sqrt(abs(x-5))')
    together = sqrt(abs(x-5))
    assert(inner == 2i && reversed == 2 && together == reversed)

    disp('【3.3.1　先减去零点和先取绝对值】')
    disp('>> x = -4;')
    x = -4;
    disp('>> late = abs(x-5)')
    late = abs(x-5)
    disp('>> early = abs(x)-5')
    early = abs(x)-5
    disp('>> score = sqrt(late)')
    score = sqrt(late)
    assert(late == 9 && early == -1 && score == 3)

    disp('【3.3.1　取绝对值过早，开平方得到复数】')
    disp('>> x = -4;')
    x = -4;
    disp('>> early = abs(x)-5')
    early = abs(x)-5
    disp('>> badScore = sqrt(early)')
    badScore = sqrt(early)
    assert(early == -1 && badScore == 1i)

    disp('【3.3.2　水平放置时，两种角度单位都给出零】')
    disp('>> L = 6;')
    L = 6;
    disp('>> a = 0;')
    a = 0;
    disp('>> byRad = L*sin(a)')
    byRad = L*sin(a)
    disp('>> byDeg = L*sind(a)')
    byDeg = L*sind(a)
    assert(byRad == 0 && byDeg == 0)

    disp('【3.3.2　连杆抬起 30 度，比较两种正弦】')
    disp('>> L = 6;')
    L = 6;
    disp('>> a = 30;')
    a = 30;
    disp('>> byRad = L*sin(a)')
    byRad = L*sin(a)
    disp('>> byDeg = L*sind(a)')
    byDeg = L*sind(a)
    assert(abs(byRad+5.928189744557) < tol && abs(byDeg-3) < tol)

    disp('【3.3.2　先换算成弧度，再求端点高度】')
    disp('>> L = 6;')
    L = 6;
    disp('>> a = 30;')
    a = 30;
    disp('>> theta = deg2rad(a)')
    theta = deg2rad(a)
    disp('>> height = L*sin(theta)')
    height = L*sin(theta)
    disp('>> nested = L*sin(deg2rad(a))')
    nested = L*sin(deg2rad(a))
    disp('>> degrees = rad2deg(theta)')
    degrees = rad2deg(theta)
    assert(abs(theta-pi/6) < tol && abs(height-3) < tol)
    assert(abs(nested-height) < tol && abs(degrees-30) < tol)

    disp('【3.3.3　向左 3、向上 4，斜率能确定方向吗】')
    disp('>> dx = -3;')
    dx = -3;
    disp('>> dy = 4;')
    dy = 4;
    disp('>> slope = dy/dx')
    slope = dy/dx
    disp('>> shortWay = atand(slope)')
    shortWay = atand(slope)
    disp('>> bearing = atan2d(dy,dx)')
    bearing = atan2d(dy,dx)
    assert(abs(slope+4/3) < tol && abs(shortWay+53.130102354156) < tol)
    assert(abs(bearing-126.869897645844) < tol)

    disp('【3.3.3　两个分量同时反向，斜率不变】')
    disp('>> dx = 3;')
    dx = 3;
    disp('>> dy = -4;')
    dy = -4;
    disp('>> slope = dy/dx')
    slope = dy/dx
    disp('>> shortWay = atand(slope)')
    shortWay = atand(slope)
    disp('>> bearing = atan2d(dy,dx)')
    bearing = atan2d(dy,dx)
    assert(abs(slope+4/3) < tol && abs(shortWay+53.130102354156) < tol)
    assert(abs(bearing-shortWay) < tol)

    disp('【3.3.3　竖直向上，交换两个实参会怎样】')
    disp('>> dx = 0;')
    dx = 0;
    disp('>> dy = 4;')
    dy = 4;
    disp('>> bearing = atan2d(dy,dx)')
    bearing = atan2d(dy,dx)
    disp('>> swapped = atan2d(dx,dy)')
    swapped = atan2d(dx,dy)
    disp('>> hasDirection = (dx ~= 0) || (dy ~= 0)')
    hasDirection = (dx ~= 0) || (dy ~= 0)
    assert(bearing == 90 && swapped == 0 && hasDirection)

    disp('【3.3.3　两个分量都为零时有方向吗】')
    disp('>> dx = 0;')
    dx = 0;
    disp('>> dy = 0;')
    dy = 0;
    disp('>> hasDirection = (dx ~= 0) || (dy ~= 0)')
    hasDirection = (dx ~= 0) || (dy ~= 0)
    disp('>> rawAngle = atan2d(dy,dx)')
    rawAngle = atan2d(dy,dx)
    assert(~hasDirection && rawAngle == 0)

    disp('【3.3.3　水平向左，核对负横轴上的方向角】')
    disp('>> dx = -1;')
    dx = -1;
    disp('>> dy = 0;')
    dy = 0;
    disp('>> degrees = atan2d(dy,dx)')
    degrees = atan2d(dy,dx)
    disp('>> turn = atan2d(dx,dy)')
    turn = atan2d(dx,dy)
    assert(degrees == 180 && turn == -90)

    disp('【3.3.4　从复阻抗读出实部、虚部、模和相角】')
    disp('>> Z = complex(3,-4)')
    Z = complex(3,-4)
    disp('>> R = real(Z)')
    R = real(Z)
    disp('>> X = imag(Z)')
    X = imag(Z)
    disp('>> m = abs(Z)')
    m = abs(Z)
    disp('>> phi = angle(Z)')
    phi = angle(Z)
    assert(Z == 3-4i && R == 3 && X == -4 && m == 5)
    assert(abs(phi+0.927295218002) < tol)

    disp('【3.3.4　把相角换成度，再用两个分量核对】')
    disp('>> Z = complex(3,-4);')
    Z = complex(3,-4);
    disp('>> deg = rad2deg(angle(Z))')
    deg = rad2deg(angle(Z))
    disp('>> byParts = atan2d(imag(Z),real(Z))')
    byParts = atan2d(imag(Z),real(Z))
    disp('>> [real(Z) imag(Z) abs(Z) deg]')
    [real(Z) imag(Z) abs(Z) deg]
    assert(isequal(ans(1:3),[3 -4 5]) && abs(ans(4)+53.130102354156) < tol)
    assert(abs(deg-byParts) < tol)

    disp('【3.3.4　只改变虚部的符号】')
    disp('>> Z = complex(3,4);')
    Z = complex(3,4);
    disp('>> m = abs(Z)')
    m = abs(Z)
    disp('>> deg = rad2deg(angle(Z))')
    deg = rad2deg(angle(Z))
    disp('>> other = 3-4*1i')
    other = 3-4*1i
    assert(Z == 3+4i && m == 5 && abs(deg-53.130102354156) < tol)
    assert(other == complex(3,-4))

    disp('【3.3.5　十进制科学记数、自然指数和两种对数】')
    disp('>> one = 1e3')
    one = 1e3
    disp('>> two = exp(3)')
    two = exp(3)
    disp('>> saved = exp(-1)')
    saved = exp(-1)
    disp('>> back = log(saved)')
    back = log(saved)
    disp('>> power10 = log10(100)')
    power10 = log10(100)
    assert(one == 1000 && abs(two-20.085536923188) < tol)
    assert(abs(saved-0.367879441171) < tol && abs(back+1) < tol)
    assert(abs(power10-2) < tol)

    disp('【3.3.5　从 100 mV 降到 10 mV 需要多久】')
    disp('>> start_mV = 100;')
    start_mV = 100;
    disp('>> target_mV = 10;')
    target_mV = 10;
    disp('>> tau_ms = 2;')
    tau_ms = 2;
    disp('>> ratio = target_mV/start_mV')
    ratio = target_mV/start_mV
    disp('>> exponent = log(ratio)')
    exponent = log(ratio)
    disp('>> wait_ms = -tau_ms*exponent')
    wait_ms = -tau_ms*exponent
    disp('>> back_mV = start_mV*exp(-wait_ms/tau_ms)')
    back_mV = start_mV*exp(-wait_ms/tau_ms)
    assert(abs(ratio-0.1) < tol && abs(exponent+2.302585092994) < tol)
    assert(abs(wait_ms-4.605170185988) < tol && abs(back_mV-target_mV) < tol)

    disp('【3.3.5　改用常用对数，把时间代回原式】')
    disp('>> start_mV = 100;')
    start_mV = 100;
    disp('>> target_mV = 10;')
    target_mV = 10;
    disp('>> tau_ms = 2;')
    tau_ms = 2;
    disp('>> bad_ms = -tau_ms*log10(target_mV/start_mV)')
    bad_ms = -tau_ms*log10(target_mV/start_mV)
    disp('>> back_mV = start_mV*exp(-bad_ms/tau_ms)')
    back_mV = start_mV*exp(-bad_ms/tau_ms)
    assert(abs(bad_ms-2) < tol && abs(back_mV-36.787944117144) < tol)
    assert(abs(back_mV-target_mV) > 1)

    disp('【3.3.5　目标与初始值之比为 0 和 1 时能否求解】')
    disp('>> ratio = 0;')
    ratio = 0;
    disp('>> allowed = (ratio > 0) && (ratio <= 1)')
    allowed = (ratio > 0) && (ratio <= 1)
    assert(~allowed)
    disp('>> ratio = 1;')
    ratio = 1;
    disp('>> allowed = (ratio > 0) && (ratio <= 1)')
    allowed = (ratio > 0) && (ratio <= 1)
    assert(allowed)
    disp('>> wait_ms = -2*log(ratio)')
    wait_ms = -2*log(ratio)
    assert(wait_ms == 0)

    disp('【3.3.5　目标高于初始值，算出的时刻在起点之前】')
    disp('>> ratio = 2;')
    ratio = 2;
    disp('>> exponent = log(ratio)')
    exponent = log(ratio)
    disp('>> candidate_ms = -2*exponent')
    candidate_ms = -2*exponent
    disp('>> allowed = (ratio > 0) && (ratio <= 1)')
    allowed = (ratio > 0) && (ratio <= 1)
    assert(abs(exponent-0.693147180560) < tol && abs(candidate_ms+1.386294361120) < tol)
    assert(candidate_ms < 0 && ~allowed)

    disp('【3.3.6　练习 1，复数信号的相位在哪个象限】')
    disp('>> z = complex(-4,3);')
    z = complex(-4,3);
    disp('>> amp = abs(z)')
    amp = abs(z)
    disp('>> a = atand(imag(z)/real(z))')
    a = atand(imag(z)/real(z))
    disp('>> b = rad2deg(angle(z))')
    b = rad2deg(angle(z))
    disp('>> c = atan2d(imag(z),real(z))')
    c = atan2d(imag(z),real(z))
    assert(amp == 5 && abs(a+36.869897645844) < tol)
    assert(abs(b-143.130102354156) < tol && abs(c-b) < tol)

    disp('【3.3.6　练习 1，实部和虚部一起变号】')
    disp('>> z = complex(4,-3);')
    z = complex(4,-3);
    disp('>> amp = abs(z)')
    amp = abs(z)
    disp('>> a = atand(imag(z)/real(z))')
    a = atand(imag(z)/real(z))
    disp('>> b = rad2deg(angle(z))')
    b = rad2deg(angle(z))
    disp('>> c = atan2d(imag(z),real(z))')
    c = atan2d(imag(z),real(z))
    assert(amp == 5 && abs(a+36.869897645844) < tol)
    assert(abs(b-a) < tol && abs(c-b) < tol)

    disp('【3.3.6　练习 2，连杆端点降到 2 mm】')
    disp('>> L = 8;')
    L = 8;
    disp('>> a = 30;')
    a = 30;
    disp('>> tau_ms = 5;')
    tau_ms = 5;
    disp('>> target_mm = 2;')
    target_mm = 2;
    disp('>> initial_mm = L*sind(a)')
    initial_mm = L*sind(a)
    disp('>> t_ms = -tau_ms*log(target_mm/initial_mm)')
    t_ms = -tau_ms*log(target_mm/initial_mm)
    disp('>> back_mm = initial_mm*exp(-t_ms/tau_ms)')
    back_mm = initial_mm*exp(-t_ms/tau_ms)
    assert(abs(initial_mm-4) < tol && abs(t_ms-3.465735902800) < tol)
    assert(abs(back_mm-target_mm) < tol)

    disp('【3.3.6　练习 2，改为降到 1 mm】')
    disp('>> L = 8;')
    L = 8;
    disp('>> a = 30;')
    a = 30;
    disp('>> tau_ms = 5;')
    tau_ms = 5;
    disp('>> target_mm = 1;')
    target_mm = 1;
    disp('>> initial_mm = L*sind(a)')
    initial_mm = L*sind(a)
    disp('>> t_ms = -tau_ms*log(target_mm/initial_mm)')
    t_ms = -tau_ms*log(target_mm/initial_mm)
    disp('>> back_mm = initial_mm*exp(-t_ms/tau_ms)')
    back_mm = initial_mm*exp(-t_ms/tau_ms)
    assert(abs(initial_mm-4) < tol && abs(t_ms-6.931471805599) < tol)
    assert(abs(back_mm-target_mm) < tol)
end

function vector_formula_check
    % 逐组复算 3.4 的输入，包括两次预期的维度错误。
    tol = 1e-10;

    disp('【3.4.1　同一个码，比较两种分组】')
    disp('>> x = 3;')
    x = 3;
    disp('>> y = 2*x + 1')
    y = 2*x + 1
    disp('>> z = 2*(x + 1)')
    z = 2*(x + 1)
    assert(y == 7 && z == 8)

    disp('【3.4.1　只替换输入，查看两个变量】')
    disp('>> x = 3;')
    x = 3;
    disp('>> y = 2*x + 1;')
    y = 2*x + 1;
    disp('>> x = [1 2 3]')
    x = [1 2 3]
    disp('>> size(x)')
    size(x)
    disp('>> y')
    y
    disp('>> size(y)')
    size(y)
    assert(isequal(size(x),[1 3]) && isscalar(y) && y == 7)

    disp('【3.4.1　先放大，再逐项加偏移】')
    disp('>> x = [1 2 3];')
    x = [1 2 3];
    disp('>> twice = 2*x')
    twice = 2*x
    disp('>> y = twice + 1')
    y = twice + 1
    disp('>> size(y)')
    size(y)
    assert(isequal(twice,[2 4 6]) && isequal(y,[3 5 7]))

    disp('【3.4.1　两种乘法与逐笔观测，单位 mV】')
    disp('>> x = [1 2 3];')
    x = [1 2 3];
    disp('>> y = 2.*x + 1')
    y = 2.*x + 1
    disp('>> observed = [3 6 7];')
    observed = [3 6 7];
    disp('>> gap = observed - y')
    gap = observed - y
    disp('>> size(gap)')
    size(gap)
    assert(isequal(y,2*x+1) && isequal(gap,[0 1 0]))

    disp('【3.4.2　一个底数换成一行底数，保留报错】')
    disp('>> x = 3;')
    x = 3;
    disp('>> x^2')
    x^2
    disp('>> x = [1 2 3];')
    x = [1 2 3];
    disp('>> x^2')
    try
        x^2
        error('该尺寸应拒绝这次运算')
    catch err
        assert(strcmp(err.identifier,'MATLAB:mpower:notScalarAndSquareMatrix'))
        disp(err.message)
    end

    disp('【3.4.2　每个底数分别平方】')
    disp('>> x = [1 2 3];')
    x = [1 2 3];
    disp('>> squares = x.^2')
    squares = x.^2
    disp('>> size(squares)')
    size(squares)
    assert(isequal(squares,[1 4 9]))

    disp('【3.4.2　定位销的位移和距离，单位 mm】')
    disp('>> x = [1 3 5];')
    x = [1 3 5];
    disp('>> u = (3*x-3)/2')
    u = (3*x-3)/2
    disp('>> inside = u.^2 + 4^2')
    inside = u.^2 + 4^2
    disp('>> d = sqrt(inside)')
    d = sqrt(inside)
    disp('>> size(d)')
    size(d)
    assert(isequal(u,[0 3 6]) && isequal(inside,[16 25 52]) && isequal(d,[4 5 sqrt(52)]))

    disp('【3.4.2　同一个底数，四个指数，每步十分钟】')
    disp('>> ratio = 0.5;')
    ratio = 0.5;
    disp('>> steps = [0 1 2 3];')
    steps = [0 1 2 3];
    disp('>> remaining = ratio.^steps')
    remaining = ratio.^steps
    disp('>> predicted_C = 20 + 60.*remaining')
    predicted_C = 20 + 60.*remaining
    assert(isequal(remaining,[1 .5 .25 .125]) && isequal(predicted_C,[80 50 35 27.5]))

    disp('【3.4.2　把一排剩余比例变成指数，再逐项还原】')
    disp('>> fraction = [1 0.5 0.25];')
    fraction = [1 0.5 0.25];
    disp('>> exponent = log(fraction)')
    exponent = log(fraction)
    disp('>> restored = exp(exponent)')
    restored = exp(exponent)
    disp('>> size(restored)')
    size(restored)
    assert(isequal(size(exponent),[1 3]) && all(abs(exponent-[0 -log(2) -log(4)])<tol))
    assert(all(abs(restored-fraction)<tol))

    disp('【3.4.3　每路用自己的增益，再除以相同的数】')
    disp('>> reading = [2 4];')
    reading = [2 4];
    disp('>> gain = [3 2];')
    gain = [3 2];
    disp('>> scaled = reading .* gain')
    scaled = reading .* gain
    disp('>> same = scaled / 2')
    same = scaled / 2
    disp('>> each = scaled ./ 2')
    each = scaled ./ 2
    assert(isequal(scaled,[6 8]) && isequal(same,each,[3 4]))

    disp('【3.4.3　两个行向量之间省略乘号前的点】')
    disp('>> reading = [2 4];')
    reading = [2 4];
    disp('>> gain = [3 2];')
    gain = [3 2];
    disp('>> reading * gain')
    try
        reading * gain
        error('该尺寸应拒绝这次运算')
    catch err
        assert(strcmp(err.identifier,'MATLAB:innerdim'))
        disp(err.message)
    end

    disp('【3.4.3　分路换算及还原，单位 mV】')
    disp('>> scaled = [6 8];')
    scaled = [6 8];
    disp('>> scale = [2 4];')
    scale = [2 4];
    disp('>> paired = scaled ./ scale')
    paired = scaled ./ scale
    disp('>> size(paired)')
    size(paired)
    disp('>> back = paired .* scale')
    back = paired .* scale
    assert(isequal(paired,[3 2]) && isequal(back,scaled))

    disp('【3.4.3　右除得到一个数，比较乘回结果】')
    disp('>> scaled = [6 8];')
    scaled = [6 8];
    disp('>> scale = [2 4];')
    scale = [2 4];
    disp('>> common = scaled / scale')
    common = scaled / scale
    disp('>> size(common)')
    size(common)
    disp('>> back = common * scale')
    back = common * scale
    disp('>> gap = scaled - back')
    gap = scaled - back
    assert(isscalar(common) && abs(common-2.2)<tol && all(abs(gap-[1.6 -0.8])<tol))

    disp('【3.4.3　通道恰好成比例时，两种回算都吻合】')
    disp('>> scaled = [6 12];')
    scaled = [6 12];
    disp('>> scale = [2 4];')
    scale = [2 4];
    disp('>> paired = scaled ./ scale')
    paired = scaled ./ scale
    disp('>> common = scaled / scale')
    common = scaled / scale
    disp('>> paired .* scale')
    paired .* scale
    disp('>> common * scale')
    common * scale
    assert(isequal(paired,[3 3]) && isscalar(common) && abs(common-3)<tol)

    disp('【3.4.4　增益改成一列，查看组合表】')
    disp('>> reading = [2 4];')
    reading = [2 4];
    disp('>> gain = [3; 2]')
    gain = [3; 2]
    disp('>> grid_mV = reading .* gain')
    grid_mV = reading .* gain
    disp('>> size(grid_mV)')
    size(grid_mV)
    assert(isequal(grid_mV,[6 12;4 8]))

    disp('【3.4.4　行乘列只得到一个数】')
    disp('>> reading = [2 4];')
    reading = [2 4];
    disp('>> gain = [3; 2];')
    gain = [3; 2];
    disp('>> total = reading * gain')
    total = reading * gain
    disp('>> size(total)')
    size(total)
    assert(isequal(total,14))

    disp('【3.4.4　按通道排成两行输入，各占一行】')
    disp('>> reading = [2 4];')
    reading = [2 4];
    disp('>> gain = [3 2];')
    gain = [3 2];
    disp('>> scaled = reading .* gain')
    scaled = reading .* gain
    disp('>> size(scaled)')
    size(scaled)
    assert(isequal(scaled,[6 8]))

    disp('【3.4.4　只换增益次序，尺寸不变】')
    disp('>> reading = [2 4];')
    reading = [2 4];
    disp('>> gain = [2 3];')
    gain = [2 3];
    disp('>> scaled = reading .* gain')
    scaled = reading .* gain
    disp('>> size(scaled)')
    size(scaled)
    assert(isequal(scaled,[4 12]))

    disp('【3.4.5　同一次释放，按两个目标求时刻并代回】')
    disp('>> target_mm = [2 1];')
    target_mm = [2 1];
    disp('>> ratio = target_mm / 4')
    ratio = target_mm / 4
    disp('>> t_ms = -5*log(ratio)')
    t_ms = -5*log(ratio)
    disp('>> back_mm = 4*exp(-t_ms/5)')
    back_mm = 4*exp(-t_ms/5)
    disp('>> size(t_ms)')
    size(t_ms)
    assert(isequal(size(t_ms),[1 2]) && all(abs(t_ms-5*[log(2) log(4)])<tol) && all(abs(back_mm-target_mm)<tol))

    disp('【3.4.5　电压一行、电流一列，辨别四项和一项】')
    disp('>> v = [3 5];')
    v = [3 5];
    disp('>> i_mA = [4; 2];')
    i_mA = [4; 2];
    disp('>> grid_mW = v .* i_mA')
    grid_mW = v .* i_mA
    disp('>> total_mW = v * i_mA')
    total_mW = v * i_mA
    assert(isequal(grid_mW,[12 20;6 10]) && isequal(total_mW,22))

    disp('【3.4.5　按时间配对，再只交换电流】')
    disp('>> v = [3 5];')
    v = [3 5];
    disp('>> i_mA = [4 2];')
    i_mA = [4 2];
    disp('>> p_mW = v .* i_mA')
    p_mW = v .* i_mA
    disp('>> mixed_mW = v .* [2 4]')
    mixed_mW = v .* [2 4]
    disp('>> size(mixed_mW)')
    size(mixed_mW)
    assert(isequal(p_mW,[12 10]) && isequal(mixed_mW,[6 20]))

    disp('【3.4.5　交换两条完整记录并保留各自标签】')
    disp('>> v = [5 3];')
    v = [5 3];
    disp('>> i_mA = [2 4];')
    i_mA = [2 4];
    disp('>> p_mW = v .* i_mA')
    p_mW = v .* i_mA
    disp('>> size(p_mW)')
    size(p_mW)
    assert(isequal(p_mW,[10 12]))

    disp('【3.4.5　重建三次直线预测】')
    disp('>> x = [1 2 3];')
    x = [1 2 3];
    disp('>> y = 2.*x + 1')
    y = 2.*x + 1
    disp('>> size(y)')
    size(y)
    assert(isequal(y,[3 5 7]))
end

function diagnosis_check
    % 逐组复算 3.5 的输入，包括三次预期的维度错误。
    tol = 1e-10;

    disp('【3.5.1　重建电压】')
    disp('>> x = [1 2 3];')
    x = [1 2 3];
    disp('>> y = 2.*x + 1')
    y = 2.*x + 1
    disp('>> size(y)')
    size(y)
    assert(isequal(y,[3 5 7]))

    disp('【3.5.1　改用电子尺的三个码】')
    disp('>> x = [1 3 5];')
    x = [1 3 5];
    disp('>> u = (3*x-3)/2')
    u = (3*x-3)/2
    disp('>> size(u)')
    size(u)
    assert(isequal(u,[0 3 6]))

    disp('【3.5.1　已有 y 时试算矩阵平方】')
    disp('>> y = sqrt(u^2+16)')
    try
        y = sqrt(u^2+16)
        error('该尺寸应拒绝这次运算')
    catch err
        assert(strcmp(err.identifier,'MATLAB:mpower:notScalarAndSquareMatrix'))
        disp(err.message)
    end

    disp('【3.5.1　逐个读出工作区的值】')
    disp('>> u')
    u
    disp('>> y')
    y
    disp('>> size(y)')
    size(y)
    disp('>> exist(''y'',''var'')')
    exist('y','var')
    assert(isequal(u,[0 3 6]) && isequal(y,[3 5 7]) && exist('y','var') == 1)

    disp('【3.5.1　只清除旧电压】')
    disp('>> clear y')
    clear y
    disp('>> exist(''y'',''var'')')
    exist('y','var')
    disp('>> u')
    u
    assert(isequal(u,[0 3 6]) && exist('y','var') == 0)

    disp('【3.5.1　没有 y 时重试原式】')
    disp('>> y = sqrt(u^2+16)')
    try
        y = sqrt(u^2+16)
        error('该尺寸应拒绝这次运算')
    catch err
        assert(strcmp(err.identifier,'MATLAB:mpower:notScalarAndSquareMatrix'))
        disp(err.message)
    end

    disp('【3.5.1　查名字是否出现】')
    disp('>> exist(''y'',''var'')')
    exist('y','var')
    assert(exist('y','var') == 0)

    disp('【3.5.1　只改一个运算符】')
    disp('>> y = sqrt(u.^2+16)')
    y = sqrt(u.^2+16)
    disp('>> size(y)')
    size(y)
    assert(isequal(size(y),[1 3]) && all(abs(y-[4 5 sqrt(52)]) < tol))

    disp('【3.5.1　把位移与距离分开命名】')
    disp('>> x = [1 3 5];')
    x = [1 3 5];
    disp('>> u = (3*x-3)/2;')
    u = (3*x-3)/2;
    disp('>> d_mm = sqrt(u.^2+16)')
    d_mm = sqrt(u.^2+16)
    assert(isequal(d_mm,y))

    disp('【3.5.1　退回单个输入】')
    disp('>> u = 3;')
    u = 3;
    disp('>> y = sqrt(u^2+16)')
    y = sqrt(u^2+16)
    assert(y == 5)

    disp('【3.5.2　用新换算结果覆盖旧电压】')
    disp('>> y = [3 5 7];')
    y = [3 5 7];
    disp('>> x = [-1 0 2];')
    x = [-1 0 2];
    disp('>> num = 2.*x-4')
    num = 2.*x-4
    disp('>> den = x+1')
    den = x+1
    disp('>> y = num./den')
    y = num./den
    assert(isequal(y,[-Inf -4 0]) && isequal(num,[-6 -4 0]) && isequal(den,[0 1 3]))

    disp('【3.5.2　逐项查找再判断整行】')
    disp('>> ok = isfinite(y)')
    ok = isfinite(y)
    disp('>> all(ok)')
    all(ok)
    assert(isequal(ok,logical([0 1 1])) && ~all(ok))

    disp('【3.5.2　零与三种非有限结果】')
    disp('>> a = [0 -6 6 0];')
    a = [0 -6 6 0];
    disp('>> b = [3 0 0 0];')
    b = [3 0 0 0];
    disp('>> z = a./b')
    z = a./b
    disp('>> isfinite(z)')
    isfinite(z)
    disp('>> isinf(z)')
    isinf(z)
    disp('>> isnan(z)')
    isnan(z)
    assert(isequaln(z,[0 -Inf Inf NaN]) && isequal(isfinite(z),logical([1 0 0 0])) && isequal(isinf(z),logical([0 1 1 0])) && isequal(isnan(z),logical([0 0 0 1])))

    disp('【3.5.2　比较与判别】')
    disp('>> NaN == NaN')
    NaN == NaN
    disp('>> isnan(NaN)')
    isnan(NaN)
    assert(~(NaN == NaN) && isnan(NaN))

    disp('【3.5.2　换一批正常读数】')
    disp('>> x = [0 2 5];')
    x = [0 2 5];
    disp('>> y = (2.*x-4)./(x+1)')
    y = (2.*x-4)./(x+1)
    disp('>> pass = (x >= 0) & isfinite(y)')
    pass = (x >= 0) & isfinite(y)
    disp('>> all(pass)')
    all(pass)
    assert(isequal(y,[-4 0 1]) && all(pass))

    disp('【3.5.2　有限也可能超出协议】')
    disp('>> x = [0 2 -2];')
    x = [0 2 -2];
    disp('>> y = (2.*x-4)./(x+1)')
    y = (2.*x-4)./(x+1)
    disp('>> all(isfinite(y))')
    all(isfinite(y))
    disp('>> pass = (x >= 0) & isfinite(y)')
    pass = (x >= 0) & isfinite(y)
    disp('>> all(pass)')
    all(pass)
    assert(isequal(y,[-4 0 8]) && all(isfinite(y)) && isequal(pass,logical([1 1 0])) && ~all(pass))

    disp('【3.5.3　移动根号的终点】')
    disp('>> u = [-3 0 3];')
    u = [-3 0 3];
    disp('>> d = sqrt(u.^2+16)')
    d = sqrt(u.^2+16)
    disp('>> b = sqrt(u.^2)+16')
    b = sqrt(u.^2)+16
    disp('>> all(isfinite(b))')
    all(isfinite(b))
    assert(isequal(d,[5 4 5]) && isequal(b,[19 16 19]) && all(isfinite(b)))

    disp('【3.5.3　核对三个已知位置】')
    disp('>> u = [-3 0 3];')
    u = [-3 0 3];
    disp('>> c = sqrt(3.*abs(u)+16)')
    c = sqrt(3.*abs(u)+16)
    disp('>> c == d')
    c == d
    assert(isequal(c,[5 4 5]) && all(c == d))

    disp('【3.5.3　另选一个位置】')
    disp('>> u = 6;')
    u = 6;
    disp('>> d = sqrt(u.^2+16)')
    d = sqrt(u.^2+16)
    disp('>> c = sqrt(3.*abs(u)+16)')
    c = sqrt(3.*abs(u)+16)
    disp('>> c < abs(u)')
    c < abs(u)
    assert(abs(d-7.21110255093) < tol && abs(c-5.83095189485) < tol && c < abs(u))

    disp('【3.5.4　行向量上的旧功率】')
    disp('>> p_W = [2 4 8];')
    p_W = [2 4 8];
    disp('>> v = [2 3 4];')
    v = [2 3 4];
    disp('>> p_W = v^2/2')
    try
        p_W = v^2/2
        error('该尺寸应拒绝这次运算')
    catch err
        assert(strcmp(err.identifier,'MATLAB:mpower:notScalarAndSquareMatrix'))
        disp(err.message)
    end
    assert(isequal(p_W,[2 4 8]))

    disp('【3.5.4　旧功率和本次功率】')
    disp('>> p_W')
    p_W
    disp('>> p_W = v.^2/2')
    p_W = v.^2/2
    assert(isequal(p_W,[2 4.5 8]))

    disp('【3.5.4　两通道的差与和】')
    disp('>> left = [0 2 4 1];')
    left = [0 2 4 1];
    disp('>> right = [0 2 0 3];')
    right = [0 2 0 3];
    disp('>> total = left + right')
    total = left + right
    disp('>> r = (left-right)./total')
    r = (left-right)./total
    disp('>> ok = isfinite(r)')
    ok = isfinite(r)
    assert(isequaln(r,[NaN 0 1 -0.5]) && isequal(ok,logical([0 1 1 1])))

    disp('【3.5.4　交换两路再算一次】')
    disp('>> swapped = (right-left)./total')
    swapped = (right-left)./total
    assert(isequaln(swapped,[NaN 0 -1 0.5]) && isequaln(swapped,-r))

    disp('【3.5.4　按规程保留逐笔和整批结果】')
    disp('>> pass = (total > 0) & ok')
    pass = (total > 0) & ok
    disp('>> accepted = all(pass)')
    accepted = all(pass)
    assert(isequal(pass,logical([0 1 1 1])) && ~accepted)
end

function handle_formula_check
    % 逐组复算 3.6 的输入，包括下标越界、实参过多和矩阵求幂的三次预期错误。
    tol = 1e-10;

    disp('【3.6.1　保存一次结果】')
    disp('>> x = 10')
    x = 10
    disp('>> class(x)')
    class(x)
    disp('>> saved = 2*x+1')
    saved = 2*x+1
    disp('>> class(saved)')
    class(saved)
    assert(saved == 21 && isa(saved,'double'))

    disp('【3.6.1　创建规则并调用】')
    disp('>> f = @(x) 2.*x+1;')
    f = @(x) 2.*x+1;
    disp('>> class(f)')
    class(f)
    disp('>> [x saved]')
    [x saved]
    disp('>> value = f(3)')
    value = f(3)
    disp('>> [x saved value]')
    [x saved value]
    assert(isa(f,'function_handle') && isequal([x saved value],[10 21 7]))

    disp('【3.6.1　保留句柄和调用结果】')
    disp('>> g = f;')
    g = f;
    disp('>> y = f(1+2);')
    y = f(1+2);
    disp('>> class(g)')
    class(g)
    disp('>> class(y)')
    class(y)
    disp('>> [g(4) y saved]')
    [g(4) y saved]
    assert(isequal([g(4) y saved],[9 7 21]))

    disp('【3.6.1　使用已有函数】')
    disp('>> root = @sqrt;')
    root = @sqrt;
    disp('>> a = sqrt(9);')
    a = sqrt(9);
    disp('>> class(root)')
    class(root)
    disp('>> class(a)')
    class(a)
    disp('>> [root(9) root(16) a]')
    [root(9) root(16) a]
    assert(isa(root,'function_handle') && a==3 && root(16)==4)

    disp('【3.6.1　同样的圆括号】')
    disp('>> root(1)')
    root(1)
    disp('>> a(1)')
    a(1)
    disp('>> root(4)')
    root(4)
    assert(root(1)==1 && a(1)==3 && root(4)==2)

    disp('【3.6.1　把数值误当成函数】')
    disp('>> a(4)')
    try
        a(4)
        error('本组预期出现错误')
    catch err
        assert(strcmp(err.identifier,'MATLAB:badsubscript'))
        disp(err.message)
    end

    disp('【3.6.2　形参改名】')
    disp('>> x = 10;')
    x = 10;
    disp('>> f = @(x) 2.*x+1;')
    f = @(x) 2.*x+1;
    disp('>> g = @(p) 2.*p+1;')
    g = @(p) 2.*p+1;
    disp('>> [f(3) g(3) f(x) x]')
    [f(3) g(3) f(x) x]
    assert(isequal([f(3) g(3) f(x) x],[7 7 21 10]))

    disp('【3.6.2　把三个码排成一个输入】')
    disp('>> codes = [1 2 3];')
    codes = [1 2 3];
    disp('>> y = f(codes)')
    y = f(codes)
    disp('>> size(y)')
    size(y)
    assert(isequal(y,[3 5 7]))

    disp('【3.6.2　误传三个参数】')
    disp('>> f(1,2,3)')
    try
        f(1,2,3)
        error('本组预期出现错误')
    catch err
        assert(strcmp(err.identifier,'MATLAB:TooManyInputs'))
        disp(err.message)
    end

    disp('【3.6.2　一行与一列都是单个输入】')
    disp('>> f([1 2 3])')
    f([1 2 3])
    disp('>> col = f([1; 2; 3])')
    col = f([1; 2; 3])
    disp('>> size(col)')
    size(col)
    assert(isequal(col,[3;5;7]) && isequal(f([1 2 3]),[3 5 7]))

    disp('【3.6.2　单点平方】')
    disp('>> sq = @(u) u^2;')
    sq = @(u) u^2;
    disp('>> sq(3)')
    sq(3)
    assert(sq(3) == 9)

    disp('【3.6.2　只换成三个点】')
    disp('>> sq([0 3 6])')
    try
        sq([0 3 6])
        error('本组预期出现错误')
    catch err
        assert(strcmp(err.identifier,'MATLAB:mpower:notScalarAndSquareMatrix'))
        disp(err.message)
    end

    disp('【3.6.2　改正函数体】')
    disp('>> sq = @(u) u.^2;')
    sq = @(u) u.^2;
    disp('>> sq([0 3 6])')
    sq([0 3 6])
    disp('>> sq(3)')
    sq(3)
    assert(isequal(sq([0 3 6]),[0 9 36]) && sq(3)==9)

    disp('【3.6.3　验证标定方向】')
    disp('>> offset = @(x) (3.*x-3)./2;')
    offset = @(x) (3.*x-3)./2;
    disp('>> offset(3)')
    offset(3)
    disp('>> offset([0 1 2])')
    offset([0 1 2])
    assert(offset(3)==3 && isequal(offset([0 1 2]),[-1.5 0 1.5]))

    disp('【3.6.3　把标定结果送进距离公式】')
    disp('>> distanceAt = @(x,h) sqrt(offset(x).^2+h.^2);')
    distanceAt = @(x,h) sqrt(offset(x).^2+h.^2);
    disp('>> u = offset(3)')
    u = offset(3)
    disp('>> d = distanceAt(3,4)')
    d = distanceAt(3,4)
    disp('>> distanceAt(3,0)')
    distanceAt(3,0)
    assert(u==3 && d==5 && distanceAt(3,0)==3)

    disp('【3.6.3　让每个原码沿用同一高度】')
    disp('>> codes = [1 3 5];')
    codes = [1 3 5];
    disp('>> offset(codes)')
    offset(codes)
    disp('>> distanceAt(codes,4)')
    distanceAt(codes,4)
    disp('>> distanceAt([0 1 2],4)')
    distanceAt([0 1 2],4)
    assert(isequal(distanceAt(codes,4),[4 5 sqrt(52)]) && isequal(distanceAt([0 1 2],4),[sqrt(18.25) 4 sqrt(18.25)]))

    disp('【3.6.3　原码和高度交换位置】')
    disp('>> distanceAt(3,4)')
    distanceAt(3,4)
    disp('>> offset(4)')
    offset(4)
    disp('>> distanceAt(4,3)')
    distanceAt(4,3)
    assert(offset(4)==4.5 && distanceAt(4,3)==sqrt(29.25))

    disp('【3.6.4　创建时固定普通数值】')
    disp('>> height = 4;')
    height = 4;
    disp('>> fixed = @(u) sqrt(u.^2+height.^2);')
    fixed = @(u) sqrt(u.^2+height.^2);
    disp('>> fixed(3)')
    fixed(3)
    disp('>> height = 0;')
    height = 0;
    disp('>> [height fixed(3)]')
    [height fixed(3)]
    assert(height==0 && fixed(3)==5)

    disp('【3.6.4　保留旧句柄再创建】')
    disp('>> prior = fixed;')
    prior = fixed;
    disp('>> fixed = @(u) sqrt(u.^2+height.^2);')
    fixed = @(u) sqrt(u.^2+height.^2);
    disp('>> [prior(3) fixed(3)]')
    [prior(3) fixed(3)]
    assert(prior(3)==5 && fixed(3)==3)

    disp('【3.6.4　调用时给定高度】')
    disp('>> byHeight = @(u,h) sqrt(u.^2+h.^2);')
    byHeight = @(u,h) sqrt(u.^2+h.^2);
    disp('>> [byHeight(3,4) byHeight(3,0)]')
    [byHeight(3,4) byHeight(3,0)]
    assert(byHeight(3,4)==5 && byHeight(3,0)==3)

    disp('【3.6.4　换标定前先比较两种接口】')
    disp('>> offset = @(x) (3.*x-3)./2;')
    offset = @(x) (3.*x-3)./2;
    disp('>> distanceAt = @(x,h) sqrt(offset(x).^2+h.^2);')
    distanceAt = @(x,h) sqrt(offset(x).^2+h.^2);
    disp('>> distanceWith = @(rule,x,h) sqrt(rule(x).^2+h.^2);')
    distanceWith = @(rule,x,h) sqrt(rule(x).^2+h.^2);
    disp('>> offset(3)')
    offset(3)
    disp('>> distanceAt(3,4)')
    distanceAt(3,4)
    disp('>> distanceWith(offset,3,4)')
    distanceWith(offset,3,4)
    assert(offset(3)==3 && distanceAt(3,4)==5 && distanceWith(offset,3,4)==5)

    disp('【3.6.4　只改工作区的标定句柄】')
    disp('>> offset = @(x) 2.*(x-1);')
    offset = @(x) 2.*(x-1);
    disp('>> offset(3)')
    offset(3)
    disp('>> distanceAt(3,4)')
    distanceAt(3,4)
    disp('>> distanceWith(offset,3,4)')
    distanceWith(offset,3,4)
    assert(offset(3)==4 && distanceAt(3,4)==5 && abs(distanceWith(offset,3,4)-sqrt(32)) < tol)

    disp('【3.6.4　用新标定重新创建外层函数】')
    disp('>> distanceAt = @(x,h) sqrt(offset(x).^2+h.^2);')
    distanceAt = @(x,h) sqrt(offset(x).^2+h.^2);
    disp('>> distanceAt(3,4)')
    distanceAt(3,4)
    disp('>> distanceWith(offset,3,4)')
    distanceWith(offset,3,4)
    assert(distanceAt(3,4)==sqrt(32) && distanceWith(offset,3,4)==sqrt(32))

    disp('【3.6.5　先改增益再重建规则】')
    disp('>> gain = 2;')
    gain = 2;
    disp('>> meter = @(n) gain.*n+1;')
    meter = @(n) gain.*n+1;
    disp('>> keep = meter;')
    keep = meter;
    disp('>> first = meter(3);')
    first = meter(3);
    disp('>> gain = 4;')
    gain = 4;
    disp('>> before = meter(3)')
    before = meter(3)
    disp('>> meter = @(n) gain.*n+1;')
    meter = @(n) gain.*n+1;
    disp('>> after = meter(3)')
    after = meter(3)
    disp('>> [first keep(3) after]')
    [first keep(3) after]
    assert(isequal([first before keep(3) after],[7 7 7 13]))

    disp('【3.6.5　换一个能辨别增益的码】')
    disp('>> [keep(0) meter(0)]')
    [keep(0) meter(0)]
    disp('>> [keep(1) meter(1)]')
    [keep(1) meter(1)]
    assert(isequal([keep(0) meter(0) keep(1) meter(1)],[1 1 3 5]))

    disp('【3.6.5　同一负载换两套标定】')
    disp('>> codes = [0 2 6];')
    codes = [0 2 6];
    disp('>> readA = @(n) 5.*(n-2);')
    readA = @(n) 5.*(n-2);
    disp('>> readB = @(n) 10.*(n-2);')
    readB = @(n) 10.*(n-2);
    disp('>> powerAt = @(readV,n,R) readV(n).^2./R;')
    powerAt = @(readV,n,R) readV(n).^2./R;
    disp('>> v_mV = readA(codes)')
    v_mV = readA(codes)
    disp('>> pA_uW = powerAt(readA,codes,10)')
    pA_uW = powerAt(readA,codes,10)
    disp('>> pB_uW = powerAt(readB,codes,10)')
    pB_uW = powerAt(readB,codes,10)
    assert(isequal(v_mV,[-10 0 20]) && isequal(pA_uW,[10 0 40]) && isequal(pB_uW,[40 0 160]))

    disp('【3.6.5　只把电阻换成原来的两倍】')
    disp('>> pHalf_uW = powerAt(readA,codes,20)')
    pHalf_uW = powerAt(readA,codes,20)
    disp('>> size(pHalf_uW)')
    size(pHalf_uW)
    assert(isequal(pHalf_uW,[5 0 20]))
end

function charge_formula_check
    % 逐组复算 3.7 的输入，时间用秒，电容用法拉，电压用伏特。
    tol = 1e-10;

    disp('【3.7.2　从四个输入求出电容电压】')
    disp('>> V = 3.3;')
    V = 3.3;
    disp('>> R = 1e3;')
    R = 1e3;
    disp('>> C = 10e-6;')
    C = 10e-6;
    disp('>> t = 10e-3;')
    t = 10e-3;
    disp('>> tau = R*C')
    tau = R*C
    disp('>> z = -t/tau')
    z = -t/tau
    disp('>> left = exp(z)')
    left = exp(z)
    disp('>> v = V*(1-left)')
    v = V*(1-left)
    assert(tau == 0.01 && z == -1 && abs(left-0.367879441171442)<tol && abs(v-2.08599784413424)<tol)

    disp('【3.7.2　剩余比例与剩余电压】')
    disp('>> gap = V*left')
    gap = V*left
    disp('>> total = v+gap')
    total = v+gap
    disp('>> vRounded = V*(1-0.3679)')
    vRounded = V*(1-0.3679)
    disp('>> difference = v-vRounded')
    difference = v-vRounded
    assert(abs(gap-1.21400215586576)<tol && abs(total-V)<tol && difference>6e-5 && difference<7e-5)

    disp('【3.7.3　两种分组都通过起点】')
    disp('>> V = 3.3;')
    V = 3.3;
    disp('>> R = 1e3;')
    R = 1e3;
    disp('>> C = 10e-6;')
    C = 10e-6;
    disp('>> t = 0;')
    t = 0;
    disp('>> vCheck = V*(1-exp(-t/(R*C)))')
    vCheck = V*(1-exp(-t/(R*C)))
    disp('>> vBad = V*(1-exp(-t/R*C))')
    vBad = V*(1-exp(-t/R*C))
    assert(vCheck == 0 && vBad == 0)

    disp('【3.7.3　在一个时间常数处拆开指数】')
    disp('>> t = 10e-3;')
    t = 10e-3;
    disp('>> z = -t/(R*C)')
    z = -t/(R*C)
    disp('>> zBad = -t/R*C')
    zBad = -t/R*C
    disp('>> vCheck = V*(1-exp(z))')
    vCheck = V*(1-exp(z))
    disp('>> vBad = V*(1-exp(zBad))')
    vBad = V*(1-exp(zBad))
    assert(z==-1 && abs(zBad+1e-10)<1e-20 && abs(vCheck-v)<tol && vBad>3.29e-10 && vBad<3.31e-10)

    disp('【3.7.3　横坐标数值相同而单位不同】')
    disp('>> tau = R*C;')
    tau = R*C;
    disp('>> t_ms = 10;')
    t_ms = 10;
    disp('>> zWrong = -t_ms/tau')
    zWrong = -t_ms/tau
    disp('>> asSeconds = V*(1-exp(zWrong))')
    asSeconds = V*(1-exp(zWrong))
    disp('>> t = t_ms*1e-3;')
    t = t_ms*1e-3;
    disp('>> zRight = -t/tau')
    zRight = -t/tau
    disp('>> asMillis = V*(1-exp(zRight))')
    asMillis = V*(1-exp(zRight))
    assert(zWrong==-1000 && asSeconds==V && zRight==-1 && asMillis==v)

    disp('【3.7.3　显示到四位与实际算到零】')
    disp('>> remainder = exp(zWrong)')
    remainder = exp(zWrong)
    disp('>> remainder == 0')
    remainder == 0
    disp('>> near = V*(1-exp(-12))')
    near = V*(1-exp(-12))
    disp('>> near == V')
    near == V
    disp('>> V-near')
    V-near
    assert(remainder==0 && near<V && V-near>2e-5 && V-near<2.1e-5)

    disp('【3.7.4　按顺序计算三个时刻】')
    disp('>> V = 3.3;')
    V = 3.3;
    disp('>> tau = 10e-3;')
    tau = 10e-3;
    disp('>> voltage = @(s) V.*(1-exp(-s./tau));')
    voltage = @(s) V.*(1-exp(-s./tau));
    disp('>> times = [0 10 20]*1e-3;')
    times = [0 10 20]*1e-3;
    disp('>> ratios = times./tau')
    ratios = times./tau
    disp('>> values = voltage(times)')
    values = voltage(times)
    disp('>> shape = size(values)')
    shape = size(values)
    assert(isequal(ratios,[0 1 2]) && isequal(shape,[1 3]) && max(abs(values-[0 v 2.85339356531918]))<tol)

    disp('【3.7.4　把同一组时刻排成一列】')
    disp('>> column = [0;10;20]*1e-3;')
    column = [0;10;20]*1e-3;
    disp('>> columnV = voltage(column)')
    columnV = voltage(column)
    disp('>> size(columnV)')
    size(columnV)
    assert(isequal(columnV,values.') && isequal(size(columnV),[3 1]))

    disp('【3.7.4　每隔十毫秒还剩多少压差】')
    disp('>> gaps = V-values')
    gaps = V-values
    disp('>> factor = exp(-1)')
    factor = exp(-1)
    disp('>> predicted = gaps.*factor')
    predicted = gaps.*factor
    disp('>> next = V-voltage(times+tau)')
    next = V-voltage(times+tau)
    assert(max(abs(next-predicted))<tol && all(next>0))

    disp('【3.7.4　五个时间常数以后还差多少】')
    disp('>> tLate = 5*tau')
    tLate = 5*tau
    disp('>> vLate = voltage(tLate)')
    vLate = voltage(tLate)
    disp('>> gap_mV = (V-vLate)*1e3')
    gap_mV = (V-vLate)*1e3
    disp('>> reached = 100*vLate/V')
    reached = 100*vLate/V
    assert(abs(vLate-3.27776477490302)<tol && abs(gap_mV-22.23522509698)<tol && abs(reached-99.3262053000915)<tol)

    disp('【3.7.5　换电容后保持读数时刻】')
    disp('>> V = 3.3;')
    V = 3.3;
    disp('>> R = 1e3;')
    R = 1e3;
    disp('>> C = 10e-6;')
    C = 10e-6;
    disp('>> t = 10e-3;')
    t = 10e-3;
    disp('>> tau = R*C;')
    tau = R*C;
    disp('>> voltage = @(s) V.*(1-exp(-s./tau));')
    voltage = @(s) V.*(1-exp(-s./tau));
    disp('>> before = voltage(t)')
    before = voltage(t)
    disp('>> C = 20e-6;')
    C = 20e-6;
    disp('>> [tau R*C]')
    [tau R*C]
    disp('>> after = voltage(t)')
    after = voltage(t)
    assert(tau==0.01 && R*C==0.02 && before==after && before==v)

    disp('【3.7.5　更新工作区再重建函数】')
    disp('>> tau = R*C')
    tau = R*C
    disp('>> oldCurve = voltage(t)')
    oldCurve = voltage(t)
    disp('>> voltage = @(s) V.*(1-exp(-s./tau));')
    voltage = @(s) V.*(1-exp(-s./tau));
    disp('>> newCurve = voltage(t)')
    newCurve = voltage(t)
    disp('>> vLater = voltage(2*t)')
    vLater = voltage(2*t)
    assert(tau==0.02 && oldCurve==v && abs(newCurve-1.29844882294831)<tol && vLater==v)

    disp('【3.7.5　把时间常数也作为实参】')
    disp('>> model = @(s,T) V.*(1-exp(-s./T));')
    model = @(s,T) V.*(1-exp(-s./T));
    disp('>> times = [0 10 20]*1e-3;')
    times = [0 10 20]*1e-3;
    disp('>> tau1 = R*10e-6;')
    tau1 = R*10e-6;
    disp('>> tau2 = R*20e-6;')
    tau2 = R*20e-6;
    disp('>> v1 = model(times,tau1)')
    v1 = model(times,tau1)
    disp('>> v2 = model(times,tau2)')
    v2 = model(times,tau2)
    assert(isequal(v1,values) && isequal(v2,[0 newCurve v]))

    disp('【3.7.6　求连续电压达到门限的时刻】')
    disp('>> V = 3.3;')
    V = 3.3;
    disp('>> tau = 10e-3;')
    tau = 10e-3;
    disp('>> limit = 2;')
    limit = 2;
    disp('>> fraction = 1-limit/V')
    fraction = 1-limit/V
    disp('>> tStar = -tau*log(fraction);')
    tStar = -tau*log(fraction);
    disp('>> tStar_ms = tStar*1e3')
    tStar_ms = tStar*1e3
    disp('>> voltage = @(s) V.*(1-exp(-s./tau));')
    voltage = @(s) V.*(1-exp(-s./tau));
    disp('>> check = voltage(tStar)')
    check = voltage(tStar)
    assert(tStar_ms>9 && tStar_ms<10 && abs(check-limit)<tol)

    disp('【3.7.6　核对门限两侧的相邻采样】')
    disp('>> ticks_ms = [9 10];')
    ticks_ms = [9 10];
    disp('>> samples = voltage(ticks_ms*1e-3)')
    samples = voltage(ticks_ms*1e-3)
    disp('>> pass = samples >= limit')
    pass = samples >= limit
    assert(isequal(pass,[false true]) && samples(2)==v)

    disp('【3.7.6　换电容后复验采样时刻】')
    disp('>> tau = 20e-3;')
    tau = 20e-3;
    disp('>> voltage = @(s) V.*(1-exp(-s./tau));')
    voltage = @(s) V.*(1-exp(-s./tau));
    disp('>> tStar_ms = -tau*log(1-limit/V)*1e3')
    tStar_ms = -tau*log(1-limit/V)*1e3
    disp('>> ticks_ms = [18 19];')
    ticks_ms = [18 19];
    disp('>> samples = voltage(ticks_ms*1e-3)')
    samples = voltage(ticks_ms*1e-3)
    disp('>> pass = samples >= limit')
    pass = samples >= limit
    assert(tStar_ms>18 && tStar_ms<19 && isequal(pass,[false true]))

    disp('【3.7.6　两种元件组合的电压】')
    disp('>> V = 3.3;')
    V = 3.3;
    disp('>> model = @(s,T) V.*(1-exp(-s./T));')
    model = @(s,T) V.*(1-exp(-s./T));
    disp('>> times = [10 20]*1e-3;')
    times = [10 20]*1e-3;
    disp('>> tauA = 1e3*20e-6;')
    tauA = 1e3*20e-6;
    disp('>> tauB = 2e3*10e-6;')
    tauB = 2e3*10e-6;
    disp('>> [tauA tauB]')
    [tauA tauB]
    disp('>> a = model(times,tauA)')
    a = model(times,tauA)
    disp('>> b = model(times,tauB)')
    b = model(times,tauB)
    assert(isequal(a,b) && tauA==0.02 && isequal(a,[newCurve v]))

    disp('【3.7.6　增加电阻信息再求电容量】')
    disp('>> R_known = 2e3;')
    R_known = 2e3;
    disp('>> C_F = tauB/R_known')
    C_F = tauB/R_known
    disp('>> C_uF = C_F*1e6')
    C_uF = C_F*1e6
    assert(abs(C_uF-10)<tol)
end

function display_formula_check
    % 按三页复算显示限幅。输入为有限实数，长度用 mm，温度用摄氏度。

    disp('【显示限幅 A1　一个数先后与两个界限比较】')
    disp('>> lo = -2;')
    lo = -2;
    disp('>> hi = 4;')
    hi = 4;
    disp('>> u = 6;')
    u = 6;
    disp('>> low = max(u,lo)')
    low = max(u,lo)
    disp('>> shown = min(low,hi)')
    shown = min(low,hi)
    assert(low==6 && shown==4)

    disp('【显示限幅 A1　换成下限外的数】')
    disp('>> u = -3;')
    u = -3;
    disp('>> low = max(u,lo)')
    low = max(u,lo)
    disp('>> shown = min(low,hi)')
    shown = min(low,hi)
    assert(low==-2 && shown==-2)

    disp('【显示限幅 A1　整行找极值或逐项比较】')
    disp('>> u = [-3 -2 0 4 6];')
    u = [-3 -2 0 4 6];
    disp('>> peak = max(u)')
    peak = max(u)
    disp('>> bottom = min(u)')
    bottom = min(u)
    disp('>> lowLimited = max(u,lo)')
    lowLimited = max(u,lo)
    disp('>> size(lowLimited)')
    size(lowLimited)
    assert(peak==6 && bottom==-3 && isequal(lowLimited,[-2 -2 0 4 6]))

    disp('【显示限幅 A1　用一次调用合并两次比较】')
    disp('>> shown = min(lowLimited,hi)')
    shown = min(lowLimited,hi)
    disp('>> displayPos = @(p) min(max(p,lo),hi);')
    displayPos = @(p) min(max(p,lo),hi);
    disp('>> again = displayPos(u)')
    again = displayPos(u)
    disp('>> size(again)')
    size(again)
    assert(isequal(shown,[-2 -2 0 4 4]) && isequal(again,shown))

    disp('【显示限幅 A2　程序清单 3.4　按列核对定位销读数】')
    disp('>> % 码值已经通过协议检查。位移、距离和高度的单位均为 mm。')
    % 码值已经通过协议检查。位移、距离和高度的单位均为 mm。
    disp('>> codes = [1 3 5];')
    codes = [1 3 5];
    disp('>> height_mm = 4;')
    height_mm = 4;
    disp('>> offset = @(x) (3.*x-3)./2;')
    offset = @(x) (3.*x-3)./2;
    disp('>> distanceAt = @(x,h) sqrt(offset(x).^2 + h.^2);')
    distanceAt = @(x,h) sqrt(offset(x).^2 + h.^2);
    disp('>> displayPos = @(u) min(max(u,-2),4);')
    displayPos = @(u) min(max(u,-2),4);
    disp('>> offset_mm = offset(codes);')
    offset_mm = offset(codes);
    disp('>> distance_mm = distanceAt(codes,height_mm);')
    distance_mm = distanceAt(codes,height_mm);
    disp('>> shown_mm = displayPos(offset_mm);')
    shown_mm = displayPos(offset_mm);
    disp('>> disp(''从上到下依次是码值、水平位移、距离、显示位移。长度单位为 mm。'')')
    disp('从上到下依次是码值、水平位移、距离、显示位移。长度单位为 mm。')
    disp('>> result = [codes; offset_mm; distance_mm; shown_mm]')
    result = [codes; offset_mm; distance_mm; shown_mm]
    assert(isequal(result,[1 3 5;0 3 6;4 5 sqrt(52);0 3 4]))

    disp('【显示限幅 A2　显示值参与几何公式】')
    disp('>> fromScreen = sqrt(shown_mm.^2 + height_mm.^2)')
    fromScreen = sqrt(shown_mm.^2 + height_mm.^2)
    disp('>> fromOffset = distance_mm')
    fromOffset = distance_mm
    disp('>> lost_mm = fromOffset-fromScreen')
    lost_mm = fromOffset-fromScreen
    assert(isequal(fromScreen,[4 5 sqrt(32)]) && isequal(fromOffset,[4 5 sqrt(52)]) && abs(lost_mm(3)-1.5542483014)<1e-9)

    disp('【显示限幅 A2　屏幕同为四毫米的两次输入】')
    disp('>> u = [4 6];')
    u = [4 6];
    disp('>> onScreen = displayPos(u)')
    onScreen = displayPos(u)
    disp('>> above = u > 4')
    above = u > 4
    disp('>> distance = sqrt(u.^2 + height_mm.^2)')
    distance = sqrt(u.^2 + height_mm.^2)
    assert(isequal(onScreen,[4 4]) && isequal(above,[false true]) && isequal(distance,[sqrt(32) sqrt(52)]))

    disp('【显示限幅 A2　换一块量程更大的显示器】')
    disp('>> wide = @(p) min(max(p,-2),8);')
    wide = @(p) min(max(p,-2),8);
    disp('>> fromRaw = wide(offset_mm)')
    fromRaw = wide(offset_mm)
    disp('>> fromSavedScreen = wide(shown_mm)')
    fromSavedScreen = wide(shown_mm)
    disp('>> distance_mm')
    distance_mm
    assert(isequal(fromRaw,[0 3 6]) && isequal(fromSavedScreen,[0 3 4]) && isequal(distance_mm,[4 5 sqrt(52)]))

    disp('【显示限幅 A2　端点和越界的判据】')
    disp('>> lo = -2;')
    lo = -2;
    disp('>> hi = 4;')
    hi = 4;
    disp('>> u = [-3 -2 0 4 6];')
    u = [-3 -2 0 4 6];
    disp('>> shown = displayPos(u);')
    shown = displayPos(u);
    disp('>> touch = (u == lo) | (u == hi)')
    touch = (u == lo) | (u == hi)
    disp('>> outside = (u < lo) | (u > hi)')
    outside = (u < lo) | (u > hi)
    disp('>> changed = shown ~= u')
    changed = shown ~= u
    disp('>> atEdge = (shown == lo) | (shown == hi)')
    atEdge = (shown == lo) | (shown == hi)
    assert(isequal(touch,logical([0 1 0 1 0])) && isequal(atEdge,logical([1 1 0 1 1])) && isequal(outside,logical([1 0 0 0 1])) && isequal(outside,changed))

    disp('【显示限幅 A2　换次序与换界限】')
    disp('>> upperFirst = max(min(u,hi),lo)')
    upperFirst = max(min(u,hi),lo)
    disp('>> wrong = min(max(u,hi),lo)')
    wrong = min(max(u,hi),lo)
    disp('>> ordered = lo <= hi')
    ordered = lo <= hi
    disp('>> reversed = hi <= lo')
    reversed = hi <= lo
    assert(isequal(upperFirst,shown) && isequal(wrong,[-2 -2 -2 -2 -2]) && ordered && ~reversed)

    disp('【显示限幅 A2　两个界限相同】')
    disp('>> fixed = min(max(u,1),1)')
    fixed = min(max(u,1),1)
    disp('>> fixedAgain = max(min(u,1),1)')
    fixedAgain = max(min(u,1),1)
    assert(isequal(fixed,[1 1 1 1 1]) && isequal(fixed,fixedAgain))

    disp('【显示限幅 A3　越界标志为何漏报】')
    disp('>> p = [-1 2 5];')
    p = [-1 2 5];
    disp('>> show = @(x) min(max(x,-1),3);')
    show = @(x) min(max(x,-1),3);
    disp('>> y = show(p)')
    y = show(p)
    disp('>> late = (y < -1) | (y > 3)')
    late = (y < -1) | (y > 3)
    disp('>> rawFlag = (p < -1) | (p > 3)')
    rawFlag = (p < -1) | (p > 3)
    assert(isequal(y,[-1 2 3]) && ~any(late) && isequal(rawFlag,[false false true]))

    disp('【显示限幅 A3　用端点区分误报和越界】')
    disp('>> p = [-1 2 3];')
    p = [-1 2 3];
    disp('>> y = show(p)')
    y = show(p)
    disp('>> byEdge = (y <= -1) | (y >= 3)')
    byEdge = (y <= -1) | (y >= 3)
    disp('>> rawFlag = (p < -1) | (p > 3)')
    rawFlag = (p < -1) | (p > 3)
    assert(isequal(y,p) && isequal(byEdge,[true false true]) && ~any(rawFlag))

    disp('【显示限幅 A3　原码换算与独立判断】')
    disp('>> code = [0;2;6;8;12];')
    code = [0;2;6;8;12];
    disp('>> temp = 5.*code-10')
    temp = 5.*code-10
    disp('>> alarm = temp > 35')
    alarm = temp > 35
    disp('>> size(temp)')
    size(temp)
    assert(isequal(temp,[-10;0;20;30;50]) && isequal(alarm,logical([0;0;0;0;1])))

    disp('【显示限幅 A3　同一列温度在两档的显示】')
    disp('>> showTemp = @(x,L,H) min(max(x,L),H);')
    showTemp = @(x,L,H) min(max(x,L),H);
    disp('>> narrow = showTemp(temp,0,30)')
    narrow = showTemp(temp,0,30)
    disp('>> wide = showTemp(temp,-20,60)')
    wide = showTemp(temp,-20,60)
    disp('>> fromNarrow = showTemp(narrow,-20,60)')
    fromNarrow = showTemp(narrow,-20,60)
    assert(isequal(wide,temp) && isequal(narrow,[0;0;20;30;30]) && isequal(fromNarrow,narrow))

    disp('【显示限幅 A3　显示改写和告警逐项比较】')
    disp('>> modified = narrow ~= temp')
    modified = narrow ~= temp
    disp('>> wrongAlarm = narrow > 35')
    wrongAlarm = narrow > 35
    disp('>> alarm')
    alarm
    assert(isequal(modified,logical([1;0;0;0;1])) && ~any(wrongAlarm) && isequal(alarm,logical([0;0;0;0;1])))
end

function level_formula_check
    % 逐组复算电压与分贝，包含零输入和故意写错的公式。

    disp('【电压与分贝 B1　程序清单 3.5　比较两次电压和功率】')
    disp('>> % 两个电压都是有效值。电阻用欧姆，功率用瓦。')
    % 两个电压都是有效值。电阻用欧姆，功率用瓦。
    disp('>> V1_mV = 200;')
    V1_mV = 200;
    disp('>> V1 = V1_mV*1e-3;')
    V1 = V1_mV*1e-3;
    disp('>> V2 = 0.4;')
    V2 = 0.4;
    disp('>> R = 100;')
    R = 100;
    disp('>> P1 = V1^2/R;')
    P1 = V1^2/R;
    disp('>> P2 = V2^2/R;')
    P2 = V2^2/R;
    disp('>> ratio = V2/V1')
    ratio = V2/V1
    disp('>> powerRatio = P2/P1')
    powerRatio = P2/P1
    disp('>> fromVoltage_dB = 20*log10(ratio)')
    fromVoltage_dB = 20*log10(ratio)
    disp('>> fromPower_dB = 10*log10(powerRatio)')
    fromPower_dB = 10*log10(powerRatio)
    assert(ratio==2 && powerRatio==4 && abs(fromVoltage_dB-6.02059991328)<1e-10 && abs(fromPower_dB-fromVoltage_dB)<1e-12)

    disp('【电压与分贝 B1　两个实参各自经过常用对数】')
    disp('>> power_mW = [P1 P2]*1e3')
    power_mW = [P1 P2]*1e3
    disp('>> voltageLog = log10(ratio)')
    voltageLog = log10(ratio)
    disp('>> powerLog = log10(powerRatio)')
    powerLog = log10(powerRatio)
    disp('>> [20*voltageLog 10*powerLog]')
    [20*voltageLog 10*powerLog]
    assert(max(abs(power_mW-[0.4 1.6]))<1e-12 && abs(powerLog-2*voltageLog)<1e-12)

    disp('【电压与分贝 B1　未统一毫伏和伏特】')
    disp('>> mixed = V2/V1_mV')
    mixed = V2/V1_mV
    disp('>> wrong_dB = 20*log10(mixed)')
    wrong_dB = 20*log10(mixed)
    disp('>> correct_dB = 20*log10(V2/V1)')
    correct_dB = 20*log10(V2/V1)
    disp('>> gap_dB = correct_dB-wrong_dB')
    gap_dB = correct_dB-wrong_dB
    assert(abs(gap_dB-60)<1e-10 && wrong_dB<0)

    disp('【电压与分贝 B1　换底和系数的两个错误】')
    disp('>> r = 2;')
    r = 2;
    disp('>> usingLog = 20*log(r)')
    usingLog = 20*log(r)
    disp('>> usingTen = 10*log10(r)')
    usingTen = 10*log10(r)
    disp('>> usingTwenty = 20*log10(r)')
    usingTwenty = 20*log10(r)
    disp('>> [log10(10) log(10)]')
    [log10(10) log(10)]
    assert(abs(usingLog-13.8629436112)<1e-9 && abs(2*usingTen-usingTwenty)<1e-12)

    disp('【电压与分贝 B2　先把第二只电阻换成四百欧姆】')
    disp('>> V1 = 0.2;')
    V1 = 0.2;
    disp('>> V2 = 0.4;')
    V2 = 0.4;
    disp('>> R1 = 100;')
    R1 = 100;
    disp('>> R2 = 400;')
    R2 = 400;
    disp('>> P1 = V1^2/R1;')
    P1 = V1^2/R1;
    disp('>> P2 = V2^2/R2;')
    P2 = V2^2/R2;
    disp('>> [P1 P2]*1e3')
    [P1 P2]*1e3
    disp('>> vDiff_dB = 20*log10(V2/V1)')
    vDiff_dB = 20*log10(V2/V1)
    disp('>> pDiff_dB = 10*log10(P2/P1)')
    pDiff_dB = 10*log10(P2/P1)
    assert(P1==P2 && pDiff_dB==0 && abs(vDiff_dB-6.0206)<1e-5)

    disp('【电压与分贝 B2　一个电压对应四个负载】')
    disp('>> R2 = [100 200 400 800];')
    R2 = [100 200 400 800];
    disp('>> P2 = (V2^2)./R2;')
    P2 = (V2^2)./R2;
    disp('>> power_mW = P2*1e3')
    power_mW = P2*1e3
    disp('>> powerRatio = P2./P1')
    powerRatio = P2./P1
    disp('>> pDiff_dB = 10*log10(powerRatio)')
    pDiff_dB = 10*log10(powerRatio)
    disp('>> size(pDiff_dB)')
    size(pDiff_dB)
    assert(isequal(powerRatio,[4 2 1 0.5]) && isequal(size(pDiff_dB),[1 4]) && abs(pDiff_dB(4)+3.01029995664)<1e-10)

    disp('【电压与分贝 B2　核对电阻比的方向】')
    disp('>> correction = 10*log10(R1./R2)')
    correction = 10*log10(R1./R2)
    disp('>> check = vDiff_dB+correction')
    check = vDiff_dB+correction
    disp('>> wrongWay = vDiff_dB+10*log10(R2./R1)')
    wrongWay = vDiff_dB+10*log10(R2./R1)
    assert(max(abs(check-pDiff_dB))<1e-12 && wrongWay(4)>15)

    disp('【电压与分贝 B3　用两种系数反算】')
    disp('>> V1 = 0.2;')
    V1 = 0.2;
    disp('>> gain_dB = 20*log10(0.4/V1);')
    gain_dB = 20*log10(0.4/V1);
    disp('>> ratioAgain = 10^(gain_dB/20)')
    ratioAgain = 10^(gain_dB/20)
    disp('>> V2 = V1*ratioAgain')
    V2 = V1*ratioAgain
    disp('>> change_V = V2-V1')
    change_V = V2-V1
    disp('>> powerRatio = 10^(gain_dB/10)')
    powerRatio = 10^(gain_dB/10)
    assert(abs(V2-0.4)<1e-12 && abs(powerRatio-4)<1e-12)

    disp('【电压与分贝 B3　指数的右括号放在哪里】')
    disp('>> level = 20;')
    level = 20;
    disp('>> exponent = level/20')
    exponent = level/20
    disp('>> right = 10^(level/20)')
    right = 10^(level/20)
    disp('>> wrong = 10^level/20')
    wrong = 10^level/20
    assert(exponent==1 && right==10 && wrong==5e18)

    disp('【电压与分贝 B3　只拿到两位小数时】')
    disp('>> fullV = V1*10^(gain_dB/20)')
    fullV = V1*10^(gain_dB/20)
    disp('>> fromDisplay = V1*10^(6.02/20)')
    fromDisplay = V1*10^(6.02/20)
    disp('>> error_uV = (fromDisplay-fullV)*1e6')
    error_uV = (fromDisplay-fullV)*1e6
    assert(error_uV< -27 && error_uV> -28)

    disp('【电压与分贝 B3　反向比较与零输入】')
    disp('>> ratio = [2 1 0.5 0];')
    ratio = [2 1 0.5 0];
    disp('>> level_dB = 20*log10(ratio)')
    level_dB = 20*log10(ratio)
    disp('>> finite = isfinite(level_dB)')
    finite = isfinite(level_dB)
    disp('>> back = 10.^(level_dB./20)')
    back = 10.^(level_dB./20)
    assert(isequal(finite,[true true true false]) && level_dB(4)==-Inf && max(abs(back-ratio))<1e-12)

    disp('【电压与分贝 B3　四种含零和等值的比较】')
    disp('>> first = [1 1 0 0];')
    first = [1 1 0 0];
    disp('>> second = [1 0 1 0];')
    second = [1 0 1 0];
    disp('>> r = second./first')
    r = second./first
    disp('>> D = 20*log10(r)')
    D = 20*log10(r)
    disp('>> finite = isfinite(D)')
    finite = isfinite(D)
    assert(D(1)==0 && D(2)==-Inf && D(3)==Inf && isnan(D(4)) && isequal(finite,[true false false false]))

    disp('【电压与分贝 B3　以一伏和一毫瓦为参考】')
    disp('>> V = 0.4;')
    V = 0.4;
    disp('>> R = 100;')
    R = 100;
    disp('>> P = V^2/R;')
    P = V^2/R;
    disp('>> level_dBV = 20*log10(V/1)')
    level_dBV = 20*log10(V/1)
    disp('>> level_dBm = 10*log10(P/1e-3)')
    level_dBm = 10*log10(P/1e-3)
    disp('>> back_V = 10^(level_dBV/20)')
    back_V = 10^(level_dBV/20)
    disp('>> back_mW = 10^(level_dBm/10)')
    back_mW = 10^(level_dBm/10)
    assert(abs(back_V-V)<1e-12 && abs(back_mW-1.6)<1e-12)

    disp('【电压与分贝 B3　已知电压电平和负载时】')
    disp('>> V = 10^(level_dBV/20);')
    V = 10^(level_dBV/20);
    disp('>> R = [100 400];')
    R = [100 400];
    disp('>> P_mW = (V^2)./R*1e3')
    P_mW = (V^2)./R*1e3
    disp('>> read_dBm = 10*log10(P_mW)')
    read_dBm = 10*log10(P_mW)
    disp('>> V_again = sqrt(R.*10.^(read_dBm./10)*1e-3)')
    V_again = sqrt(R.*10.^(read_dBm./10)*1e-3)
    assert(max(abs(P_mW-[1.6 0.4]))<1e-12 && max(abs(V_again-0.4))<1e-12)

    disp('【电压与分贝 B3　同一个参考下相减】')
    disp('>> V = [0.2 0.4];')
    V = [0.2 0.4];
    disp('>> R = [100 400];')
    R = [100 400];
    disp('>> P = (V.^2)./R;')
    P = (V.^2)./R;
    disp('>> volts_dBV = 20*log10(V./1)')
    volts_dBV = 20*log10(V./1)
    disp('>> watts_dBm = 10*log10(P./1e-3)')
    watts_dBm = 10*log10(P./1e-3)
    assert(abs(volts_dBV(2)-volts_dBV(1)-6.0206)<1e-5 && watts_dBm(1)==watts_dBm(2))

    disp('【电压与分贝 B4　先用相等电阻检验程序】')
    disp('>> V1 = 0.1;')
    V1 = 0.1;
    disp('>> V2 = 0.2;')
    V2 = 0.2;
    disp('>> R1 = 50;')
    R1 = 50;
    disp('>> R2 = 50;')
    R2 = 50;
    disp('>> reported = 20*log10(V2/V1)')
    reported = 20*log10(V2/V1)
    disp('>> P1 = V1^2/R1;')
    P1 = V1^2/R1;
    disp('>> P2 = V2^2/R2;')
    P2 = V2^2/R2;
    disp('>> actual = 10*log10(P2/P1)')
    actual = 10*log10(P2/P1)
    assert(abs(reported-actual)<1e-12)

    disp('【电压与分贝 B4　改一个电阻后重新求功率】')
    disp('>> R2 = 100;')
    R2 = 100;
    disp('>> P2 = V2^2/R2;')
    P2 = V2^2/R2;
    disp('>> [P1 P2]*1e3')
    [P1 P2]*1e3
    disp('>> actual = 10*log10(P2/P1)')
    actual = 10*log10(P2/P1)
    disp('>> over_dB = reported-actual')
    over_dB = reported-actual
    assert(abs(actual-3.0103)<1e-5 && abs(actual-over_dB)<1e-12)

    disp('【电压与分贝 B4　从功率表的列记录还原电压】')
    disp('>> level_dBm = [-10;0;10];')
    level_dBm = [-10;0;10];
    disp('>> R = 100;')
    R = 100;
    disp('>> to_mW = @(d) 10.^(d./10);')
    to_mW = @(d) 10.^(d./10);
    disp('>> mW = to_mW(level_dBm)')
    mW = to_mW(level_dBm)
    disp('>> V = sqrt((mW*1e-3).*R)')
    V = sqrt((mW*1e-3).*R)
    disp('>> size(V)')
    size(V)
    assert(max(abs(mW-[0.1;1;10]))<1e-12 && isequal(size(V),[3 1]) && abs(V(3)-1)<1e-12)

    disp('【电压与分贝 B4　独立检查电压电平和功率电平】')
    disp('>> dBV = 20*log10(V./1)')
    dBV = 20*log10(V./1)
    disp('>> back_dBm = 10*log10(((V.^2)./R)./1e-3)')
    back_dBm = 10*log10(((V.^2)./R)./1e-3)
    disp('>> within = abs(back_dBm-level_dBm) < 1e-10')
    within = abs(back_dBm-level_dBm) < 1e-10
    assert(max(abs(dBV-[-20;-10;0]))<1e-10 && all(within))
end

function chapter_three_end_check
    % 复习题逐行核对，失败的赋值不能覆盖先前的值。
    disp('【章末 R1　先加还是先平方】')
    disp('>> x = [2 4];')
    x = [2 4];
    disp('>> inside = x+1')
    inside = x+1
    disp('>> a = inside.^2')
    a = inside.^2
    disp('>> squares = x.^2')
    squares = x.^2
    disp('>> b = squares+1')
    b = squares+1
    disp('>> [(0+1)^2 0^2+1]')
    [(0+1)^2 0^2+1]
    assert(isequal(inside,[3 5]) && isequal(a,[9 25]) && isequal(squares,[4 16]) && isequal(b,[5 17]) && isequal(ans,[1 1]))

    disp('【章末 R2　取值位置与平方根】')
    disp('>> x = [2 4 8];')
    x = [2 4 8];
    disp('>> k = 2;')
    k = 2;
    disp('>> r = sqrt(x(k));')
    r = sqrt(x(k));
    disp('>> [k x(k) r]')
    [k x(k) r]
    assert(isequal(ans,[2 4 2]))
    disp('>> k = 3;')
    k = 3;
    disp('>> [k x(k) r]')
    [k x(k) r]
    assert(isequal(ans,[3 8 2]))
    disp('>> r = sqrt(x(k));')
    r = sqrt(x(k));
    disp('>> [k x(k) r]')
    [k x(k) r]
    assert(isequal(ans,[3 8 sqrt(8)]))
    assert(k==3 && x(k)==8 && r==sqrt(8))

    disp('【章末 R3　单独执行会报错的一行】')
    disp('>> y = [9 9];')
    y = [9 9];
    disp('>> x = [0 2];')
    x = [0 2];
    disp('>> y = x^2')
    try
        y = x^2
        error('非方行向量不应能做矩阵平方')
    catch err
        assert(strcmp(err.identifier,'MATLAB:mpower:notScalarAndSquareMatrix'))
        disp(err.message)
    end
    assert(isequal(y,[9 9]))

    disp('【章末 R3　旧值、非有限值和新值】')
    disp('>> y')
    y
    assert(isequal(y,[9 9]))
    disp('>> y = 1./x')
    y = 1./x
    disp('>> isfinite(y)')
    isfinite(y)
    assert(isequal(y,[Inf 0.5]) && isequal(ans,logical([0 1])))
    disp('>> y = x.^2')
    y = x.^2
    assert(isequal(y,[0 4]))

    disp('【章末 R4　两段连杆的高度】')
    disp('>> L = [2;4];')
    L = [2;4];
    disp('>> theta = [30 90];')
    theta = [30 90];
    disp('>> s = sind(theta)')
    s = sind(theta)
    disp('>> h = L.*s')
    h = L.*s
    disp('>> size(h)')
    size(h)
    assert(isequal(size(h),[2 2]) && max(max(abs(h-[1 2;2 4])))<1e-12)

    disp('【章末 R4　让两条记录逐项配对】')
    disp('>> L = [2 4];')
    L = [2 4];
    disp('>> h = L.*sind(theta)')
    h = L.*sind(theta)
    disp('>> size(h)')
    size(h)
    disp('>> other = L.*sin(theta)')
    other = L.*sin(theta)
    assert(isequal(size(h),[1 2]) && max(abs(h-[1 4]))<1e-12 && other(1)<0)

    disp('【章末 R5　同一电阻下的两个时刻】')
    disp('>> C = [10 20]*1e-6;')
    C = [10 20]*1e-6;
    disp('>> R = 1000;')
    R = 1000;
    disp('>> tau = R.*C')
    tau = R.*C
    disp('>> v = @(t) 3.3*(1-exp(-t./tau));')
    v = @(t) 3.3*(1-exp(-t./tau));
    disp('>> v(0)')
    v(0)
    disp('>> v(0.010)')
    v(0.010)
    assert(max(abs(tau-[0.01 0.02]))<1e-12 && isequal(v(0),[0 0]) && max(abs(v(0.010)-[2.0860 1.2984]))<5e-5)

    disp('【章末 R5　时间常数相同的两组参数】')
    disp('>> R = [1000 500];')
    R = [1000 500];
    disp('>> tau = R.*C')
    tau = R.*C
    disp('>> v = @(t) 3.3*(1-exp(-t./tau));')
    v = @(t) 3.3*(1-exp(-t./tau));
    disp('>> v(0.010)')
    v(0.010)
    assert(abs(tau(1)-tau(2))<1e-12 && max(abs(v(0.010)-2.0860))<5e-5)
end

function expression_check(root)
    cd(fullfile(root,'expressions','examples'))
    pin_distance_check
    practice = run_lab(fullfile(root,'expressions','examples','pin_distance.m'));
    assert(contains(practice,'PIN_DISTANCE_OK'))
    disp('【定位销练习　从头复算】')
    disp('>> pin_distance')
    disp(practice)

    builtin_function_check
    practice = run_lab(fullfile(root,'expressions','examples','function_checks.m'));
    assert(contains(practice,'FUNCTION_CHECKS_OK'))
    disp('【内置函数练习　从头复算】')
    disp('>> function_checks')
    disp(practice)

    vector_formula_check
    practice = run_lab(fullfile(root,'expressions','examples','vector_checks.m'));
    assert(contains(practice,'VECTOR_CHECKS_OK'))
    disp('【向量化练习　从头复算】')
    disp('>> vector_checks')
    disp(practice)

    diagnosis_check
    practice = run_lab(fullfile(root,'expressions','examples','diagnosis_checks.m'));
    assert(contains(practice,'DIAGNOSIS_CHECKS_OK'))
    disp('【判断结果练习　从头复算】')
    disp('>> diagnosis_checks')
    disp(practice)

    handle_formula_check
    practice = run_lab(fullfile(root,'expressions','examples','handle_checks.m'));
    assert(contains(practice,'HANDLE_CHECKS_OK'))
    disp('【函数句柄练习　从头复算】')
    disp('>> handle_checks')
    disp(practice)

    charge_formula_check
    practice = run_lab(fullfile(root,'expressions','examples','charge_checks.m'));
    assert(contains(practice,'CHARGE_CHECKS_OK'))
    disp('【充电练习　从头复算】')
    disp('>> charge_checks')
    disp(practice)

    display_formula_check
    practice = run_lab(fullfile(root,'expressions','examples','display_checks.m'));
    assert(contains(practice,'DISPLAY_CHECKS_OK'))
    disp('【限幅练习　从头复算】')
    disp('>> display_checks')
    disp(practice)

    level_formula_check
    practice = run_lab(fullfile(root,'expressions','examples','level_checks.m'));
    assert(contains(practice,'LEVEL_CHECKS_OK'))
    disp('【分贝练习　从头复算】')
    disp('>> level_checks')
    disp(practice)

    chapter_three_end_check
    % 主线与选读分开复算。两份脚本各自建立输入，原样保留分题回显。
    practice = run_lab(fullfile(root,'expressions','examples','p03_practice.m'));
    assert(contains(practice,'P03_PRACTICE_OK'))
    disp('【第 3 章主线练习　从头复算】')
    disp('>> p03_practice')
    disp(practice)
    extra = run_lab(fullfile(root,'expressions','examples','p03_extra.m'));
    assert(contains(extra,'P03_EXTRA_OK'))
    disp('【第 3 章选读练习　从头复算】')
    disp('>> p03_extra')
    disp(extra)

    disp('【补充实验　以下按复习用例独立编号，请按标题查找】')
    disp('【例 3.1，读出乘法、加法和分组】')
    disp('>> x = 3; y = 2*x + 1, z = 2*(x + 1)')
    x = 3;
    y = 2*x + 1
    z = 2*(x + 1)
    assert(y==7 && z==8)

    disp('>> a = 8; b = 2; [a+b a-b a*b a/b a\b a^b -a]')
    a = 8; b = 2;
    [a+b a-b a*b a/b a\b a^b -a]
    assert(isequal(ans,[10 6 16 4 0.25 64 -8]))
    disp('>> [12/2*3, 12/(2*3), 2^3^2, 2^(3^2), -2^2, (-2)^2]')
    [12/2*3, 12/(2*3), 2^3^2, 2^(3^2), -2^2, (-2)^2]
    assert(isequal(ans,[18 2 64 512 -4 4]) && 2^(-3)==1/8)
    disp('【例 3.2，先分步计算，再嵌套调用】')
    disp('>> x = 1; difference = x - 5, magnitude = abs(difference), answer = sqrt(magnitude)')
    x = 1; difference = x - 5
    magnitude = abs(difference)
    answer = sqrt(magnitude)
    disp('>> answer = sqrt(abs(x - 5))')
    answer = sqrt(abs(x - 5))
    assert(isequal([difference magnitude answer],[-4 4 2]) && sqrt(magnitude)==answer)
    disp('【例 3.3，先找分子，再看根号的范围】')
    disp('>> x = 3; wrong = 3*x-3/2, u = (3*x-3)/2')
    x = 3; wrong = 3*x-3/2
    u = (3*x-3)/2
    disp('>> inside = u^2 + 16, y = sqrt(inside), outside = sqrt(u^2) + 16')
    inside = u^2 + 16
    y = sqrt(inside)
    outside = sqrt(u^2) + 16
    assert(isequal([wrong u inside y outside],[7.5 3 25 5 19]))
    disp('>> x = 0; u = (3*x-3)/2; [u^2, -1.5^2, (-1.5)^2, sqrt(u^2)]')
    x = 0; u = (3*x-3)/2;
    [u^2, -1.5^2, (-1.5)^2, sqrt(u^2)]
    assert(isequal(ans,[2.25 -2.25 2.25 1.5]))

    disp('【例 3.4，同一表达式依次处理三列】')
    disp('>> x = [1 2 3]; y = 2.*x + 1, squares = x.^2')
    x = [1 2 3];
    y = 2.*x + 1
    squares = x.^2
    assert(isequal(y,[3 5 7]) && isequal(squares,[1 4 9]))
    disp('【回到导论，同一底数配四个指数，每步 10 分钟，温度单位 °C】')
    disp('>> ratio = 0.5; steps = [0 1 2 3]; remaining = ratio.^steps, predicted_C = 20 + 60.*remaining')
    ratio = 0.5;
    steps = [0 1 2 3];
    remaining = ratio.^steps
    predicted_C = 20 + 60.*remaining
    assert(isequal(remaining,[1 0.5 0.25 0.125]) && isequal(predicted_C,[80 50 35 27.5]))
    disp('【例 3.5，行向量的平方，先尝试矩阵幂，再按元素算距离，单位 mm】')
    disp('>> x = [1 3 5]; u = (3*x-3)/2; y = sqrt(u^2 + 16)')
    x = [1 3 5];
    u = (3*x-3)/2;
    try
        y = sqrt(u^2 + 16);
        error('行向量的矩阵平方应报错')
    catch ex
        assert(strcmp(ex.identifier,'MATLAB:mpower:notScalarAndSquareMatrix'))
        fprintf('预期报错  %s\n%s\n',ex.identifier,ex.message)
    end
    disp('>> y')
    y
    assert(isequal(y,[3 5 7]))  % 右边求值失败，仍然是例 3.4 的值。
    disp('>> y = sqrt(u.^2 + 16), size(y)')
    y = sqrt(u.^2 + 16)
    size(y)
    assert(isequal(y,[4 5 sqrt(52)]))

    disp('【例 3.6，逐项相除和矩阵右除的结果尺寸不同】')
    disp('>> reading = [2 4]; gain = [3 2]; scale = [2 4];')
    disp('>> scaled = reading .* gain, paired = scaled ./ scale, size(paired)')
    reading = [2 4]; gain = [3 2]; scale = [2 4];
    scaled = reading .* gain
    paired = scaled ./ scale
    size(paired)
    disp('>> oneNumber = scaled / scale, oneNumber * scale')
    oneNumber = scaled / scale
    oneNumber * scale
    assert(isequal(paired,[3 2]) && isscalar(oneNumber) && abs(oneNumber-2.2)<1e-12)
    disp('【例 3.7，30° 时的竖直位移，误用弧度与按度计算，单位 mm】')
    disp('>> [6*sin(30) 6*sind(30) 6*sin(deg2rad(30))]')
    [6*sin(30) 6*sind(30) 6*sin(deg2rad(30))]
    assert(6*sin(30)<0 && abs(6*sind(30)-3)<1e-12 && abs(6*sin(deg2rad(30))-3)<1e-12)
    disp('>> dx = -3; dy = 4; [atand(dy/dx) atan2d(dy,dx) atan2d(-dy,-dx)]')
    dx = -3; dy = 4;
    [atand(dy/dx) atan2d(dy,dx) atan2d(-dy,-dx)]
    assert(max(abs(ans-[-53.1301 126.8699 -53.1301]))<1e-4)
    disp('【例 3.8，分步求指数和偏差，单位 ms 和 mV】')
    disp('>> t_ms = [0 2 4]; tau_ms = 2; E0_mV = 100;')
    disp('>> -t_ms ./ tau_ms, exp(-t_ms ./ tau_ms), E_mV = E0_mV .* exp(-t_ms ./ tau_ms)')
    t_ms = [0 2 4]; tau_ms = 2; E0_mV = 100;
    -t_ms ./ tau_ms
    exp(-t_ms ./ tau_ms)
    E_mV = E0_mV .* exp(-t_ms ./ tau_ms)
    assert(max(abs(E_mV-[100 36.7879 13.5335]))<1e-4)
    disp('【衰减到 10 mV 的等待时间，单位 ms，再代回原式】')
    disp('>> wait_ms = -2*log(10/100), back_mV = 100*exp(-wait_ms/2)')
    wait_ms = -2*log(10/100)
    back_mV = 100*exp(-wait_ms/2)
    assert(abs(wait_ms-4.6052)<1e-4 && abs(back_mV-10)<1e-12)
    assert(-2*log10(0.1)==2 && log(0)==-Inf)
    disp('【例 3.9，同阻值下从电压比和功率比求增益】')
    disp('>> ratio = 0.4/0.2; fromVoltage_dB = 20*log10(ratio), fromPower_dB = 10*log10(ratio^2)')
    ratio = 0.4/0.2;
    fromVoltage_dB = 20*log10(ratio)
    fromPower_dB = 10*log10(ratio^2)
    disp('>> ratioAgain = 10^(fromVoltage_dB/20)')
    ratioAgain = 10^(fromVoltage_dB/20)
    assert(abs(fromVoltage_dB-fromPower_dB)<1e-12 && abs(ratioAgain-2)<1e-12)

    disp('【例 3.10，函数定义、调用和同名变量】')
    disp('>> f = @(x) 2.*x + 1; f(3), f([1 2 3])')
    f = @(x) 2.*x + 1;
    f(3)
    f([1 2 3])
    assert(f(3)==7 && isequal(f([1 2 3]),[3 5 7]))

    disp('>> x = 10; saved = 2*x + 1; value = f(3); [x saved value]')
    x = 10; saved = 2*x + 1; value = f(3);
    [x saved value]
    assert(isequal(ans,[10 21 7]))
    disp('【例 3.11，重建匿名函数前后】')
    disp('>> k = 2; f = @(x) k*x; k = 3; f(4)')
    k = 2; f = @(x) k*x; k = 3;
    f(4)
    assert(f(4)==8)
    disp('>> f = @(x) k*x; f(4)')
    f = @(x) k*x;
    f(4)
    assert(f(4)==12)
    disp('【例 3.12，两次比较得到指示范围内的值】')
    disp('>> u_mm = [-3 -2 0 4 6]; displayPos = @(u) min(max(u,-2),4);')
    disp('>> lowLimited = max(u_mm,-2), shown_mm = displayPos(u_mm)')
    u_mm = [-3 -2 0 4 6]; displayPos = @(u) min(max(u,-2),4);
    lowLimited = max(u_mm,-2)
    shown_mm = displayPos(u_mm)
    assert(isequal(lowLimited,[-2 -2 0 4 6]) && isequal(shown_mm,[-2 -2 0 4 4]))
    disp('【三种码值的位移、距离和显示值，单位 mm】')
    disp('>> position_demo')
    position_demo
    assert(isequal(result,[1 3 5;0 3 6;4 5 sqrt(52);0 3 4]))
    disp('【改变高度，比较已保存的高度与新传入的高度】')
    disp('>> h_mm = 4; distance = @(x) sqrt(offset(x).^2 + h_mm.^2);')
    disp('>> h_mm = 0; [distance(3) distanceAt(3,h_mm)]')
    h_mm = 4;
    distance = @(x) sqrt(offset(x).^2 + h_mm.^2);
    h_mm = 0;
    [distance(3) distanceAt(3,h_mm)]
    assert(distance(3)==5 && distanceAt(3,h_mm)==3)
    disp('>> h_mm = 4; distance = @(x) sqrt(offset(x).^2 + h_mm.^2); distance(5)')
    h_mm = 4;
    distance = @(x) sqrt(offset(x).^2 + h_mm.^2);
    distance(5)
    assert(distance(5)==sqrt(52))
    disp('>> limited_mm = sqrt(displayPos(offset(5)).^2 + h_mm.^2)')
    limited_mm = sqrt(displayPos(offset(5)).^2 + h_mm.^2)
    assert(limited_mm==sqrt(32))
    disp('【换一张标定单，核对先后次序、输入尺寸和单位】')
    disp('>> x = [2 4]; (x+1).^2, x.^2 + 1')
    x = [2 4];
    (x+1).^2
    x.^2 + 1
    assert(isequal((x+1).^2,[9 25]) && isequal(x.^2 + 1,[5 17]))
    disp('>> x = [-1 0 1]; f = @(x) 2.*x+1; g = @(x) 2.*(x+1); [f(x); g(x)]')
    x = [-1 0 1];
    f = @(x) 2.*x+1;
    g = @(x) 2.*(x+1);
    [f(x); g(x)]
    assert(isequal([f(x); g(x)],[-1 1 3; 0 2 4]))
    disp('>> convert = @(x) (2.*x-4)./(x+1); u = convert([0 2 5]), size(u)')
    convert = @(x) (2.*x-4)./(x+1); u = convert([0 2 5])
    size(u)
    assert(isequal(u,[-4 0 1]))
    disp('>> t_ms = -5*log(40/80), check_mV = 80*exp(-t_ms/5), gain_dB = 20*log10(0.5/1)')
    t_ms = -5*log(40/80)
    check_mV = 80*exp(-t_ms/5)
    gain_dB = 20*log10(0.5/1)
    assert(abs(t_ms-3.4657)<1e-4 && abs(check_mV-40)<1e-12 && abs(gain_dB+6.0206)<1e-4)
    disp('【延伸阅读，左上角的 7 和 1 来自两种算法】')
    disp('>> A = [1 2; 3 4]; A^2, A.^2')
    A = [1 2; 3 4]; A^2
    A.^2
    assert(isequal(A^2,[7 10; 15 22]) && isequal(A.^2,[1 4; 9 16]))
end

function construction_check
    format short
    format compact
    disp('【4.1　标定表与一行六个数】')
    disp('>> one = [1 3]')
    one = [1 3]
    disp('>> A = [1 3; 2 6; 3 7]')
    A = [1 3; 2 6; 3 7]
    disp('>> flat = [1 3 2 6 3 7]')
    flat = [1 3 2 6 3 7]
    assert(isequal(one,[1 3]) && isequal(A,[1 3;2 6;3 7]) && isequal(flat,[1 3 2 6 3 7]))
    disp('【4.1　两种分号】')
    disp('>> row = [1,3];')
    row = [1,3];
    disp('>> col = [1;3];')
    col = [1;3];
    disp('>> row')
    row
    disp('>> col')
    col
    assert(isequal(row,[1 3]) && isequal(col,[1;3]))
    disp('【4.1　少写末项，单独执行】')
    disp('>> A = [1 3; 2 6; 3]')
    try
        A = [1 3; 2 6; 3]
        error('arrays:RowWidth','末行缺项应构造失败')
    catch problem
        assert(strcmp(problem.identifier,'MATLAB:catenate:dimensionMismatch'))
        disp(problem.identifier)
        disp(problem.message)
    end
    assert(isequal(A,[1 3;2 6;3 7]))
    disp('【4.1　查旧值并按底稿重写】')
    disp('>> A')
    A
    disp('>> A = [1 3; 2 6; 3 7]')
    A = [1 3; 2 6; 3 7]
    assert(isequal(A,[1 3;2 6;3 7]))
    disp('【4.1　一个输出和两个输出】')
    disp('>> A = [1 3; 2 6; 3 7];')
    A = [1 3; 2 6; 3 7];
    disp('>> shape = size(A)')
    shape = size(A)
    disp('>> [nr,nc] = size(A)')
    [nr,nc] = size(A)
    disp('>> items = numel(A)')
    items = numel(A)
    assert(isequal(shape,[3 2]) && nr==3 && nc==2 && items==6)
    disp('【4.1　换成一笔再数】')
    disp('>> A = [1 3; 2 6; 3 7];')
    A = [1 3; 2 6; 3 7];
    disp('>> [size(A,1) size(A,2) numel(A) length(A)]')
    [size(A,1) size(A,2) numel(A) length(A)]
    disp('>> B = [1 3];')
    B = [1 3];
    disp('>> [size(B,1) size(B,2) numel(B) length(B)]')
    [size(B,1) size(B,2) numel(B) length(B)]
    assert(length(A)==3 && size(A,1)==3 && size(B,1)==1 && length(B)==2 && numel(B)==2)
    disp('【4.1　保存的尺寸】')
    disp('>> B = [1 3];')
    B = [1 3];
    disp('>> s = size(B);')
    s = size(B);
    disp('>> B = [1 3; 2 6; 3 7];')
    B = [1 3; 2 6; 3 7];
    disp('>> s')
    s
    disp('>> size(B)')
    size(B)
    assert(isequal(s,[1 2]) && isequal(size(B),[3 2]))
    disp('【4.1　指定步长】')
    disp('>> t = 0:3:10')
    t = 0:3:10
    disp('>> hit = 0:2:4')
    hit = 0:2:4
    disp('>> ids = 1:3')
    ids = 1:3
    assert(isequal(t,[0 3 6 9]) && isequal(hit,[0 2 4]) && isequal(ids,[1 2 3]))
    disp('【4.1　指定点数】')
    disp('>> u = linspace(0,10,4)')
    u = linspace(0,10,4)
    disp('>> v = linspace(0,10,5)')
    v = linspace(0,10,5)
    disp('>> last = linspace(0,10,1)')
    last = linspace(0,10,1)
    assert(all(abs(u-[0 10/3 20/3 10])<1e-12) && isequal(v,[0 2.5 5 7.5 10]) && last==10)
    disp('【4.1　倒序与空向量】')
    disp('>> up = 3:1;')
    up = 3:1;
    disp('>> size(up)')
    size(up)
    disp('>> numel(up)')
    numel(up)
    disp('>> down = 3:-1:1')
    down = 3:-1:1
    disp('>> grid_ms = linspace(3,1,3)')
    grid_ms = linspace(3,1,3)
    assert(isequal(size(up),[1 0]) && isempty(up) && isequal(down,[3 2 1]) && isequal(down,grid_ms))
    disp('【4.1　预留三行两列】')
    disp('>> A = [1 3; 2 6; 3 7];')
    A = [1 3; 2 6; 3 7];
    disp('>> B = zeros(3,2)')
    B = zeros(3,2)
    disp('>> C = zeros(size(A))')
    C = zeros(size(A))
    disp('>> S = zeros(3)')
    S = zeros(3)
    assert(isequal(B,C,zeros(3,2)) && isequal(S,zeros(3,3)))
    disp('【4.1　两次计数】')
    disp('>> M = zeros(3,2);')
    M = zeros(3,2);
    disp('>> received = 0;')
    received = 0;
    assert(received==0 && isequal(M,zeros(3,2)))
    disp('>> M')
    M
    disp('>> received')
    received
    disp('>> received = received + 1;')
    received = received + 1;
    disp('>> M')
    M
    disp('>> received')
    received
    assert(received==1 && isequal(M,zeros(3,2)))
    disp('【4.1　小测与倒排】')
    disp('>> H = [0 2 4; 5 1 3];')
    H = [0 2 4; 5 1 3];
    disp('>> [length(H) size(H,1) numel(H)]')
    [length(H) size(H,1) numel(H)]
    disp('>> size(zeros(size(H)))')
    size(zeros(size(H)))
    disp('>> back = 11:-3:1')
    back = 11:-3:1
    assert(length(H)==3 && size(H,1)==2 && numel(H)==6 && isequal(back,[11 8 5 2]))
    disp('【4.1　定时器计划与双通道记录】')
    disp('>> build_array')
    build_array
    assert(isequal(size(B),[4 3]) && received==2 && t(2)==6 && u(2)==7)
end

function [A,predicted,residual] = indexing_check
    % 保留例 4.1 的输入和计算结果，供 4.3.1 对照修改前后的残差。
    format compact
    format short
    disp('【4.2　程序清单 4.1　按两个方向读同一份记录】')
    disp('>> example04')
    example04
    assert(isequal(A,[1 3;2 6;3 7]) && isequal(A(2,:),[2 6]) && isequal(A(:,2),[3;6;7]))
    disp('【4.2　位置和码值】')
    disp('>> A = [1 3; 2 6; 3 7];')
    A = [1 3; 2 6; 3 7];
    disp('>> [A(2,1) A(1,2)]')
    [A(2,1) A(1,2)]
    disp('>> B = [8 3; 4 6; 9 7];')
    B = [8 3; 4 6; 9 7];
    disp('>> B(2,:)')
    B(2,:)
    disp('>> B(2,1)')
    B(2,1)
    assert(A(2,1)==2 && A(1,2)==3 && isequal(B(2,:),[4 6]) && B(2,1)==4)
    disp('【4.2　不存在的第零行】')
    disp('>> A(0,1)')
    try
        A(0,1)
        error('arrays:ExpectedIndexError','无效下标不应读取成功')
    catch problem
        assert(strcmp(problem.identifier,'MATLAB:badsubscript'))
        disp(problem.identifier)
        disp(problem.message)
    end
    disp('【4.2　读第一笔、末笔和第二笔电压】')
    disp('>> A(1,2)')
    A(1,2)
    disp('>> A(3,2)')
    A(3,2)
    disp('>> A(2,2)')
    A(2,2)
    assert(isequal([A(1,2) A(3,2) A(2,2)],[3 7 6]))
    disp('【4.2　按名单重读】')
    disp('>> A = [1 3; 2 6; 3 7];')
    A = [1 3; 2 6; 3 7];
    disp('>> A([3 1],:)')
    A([3 1],:)
    disp('>> A([end 1 end],2)')
    A([end 1 end],2)
    assert(isequal(A([3 1],:),[3 7;1 3]) && isequal(A([end 1 end],2),[7;3;7]))
    disp('【4.2　全组合与指定两格】')
    disp('>> A([3 1],[2 1])')
    A([3 1],[2 1])
    disp('>> B = [8 3; 4 6; 9 7];')
    B = [8 3; 4 6; 9 7];
    disp('>> B([3 2],[2 1])')
    B([3 2],[2 1])
    disp('>> [B(3,2) B(2,1)]')
    [B(3,2) B(2,1)]
    assert(isequal(A([3 1],[2 1]),[7 3;3 1]) && ...
        isequal(B([3 2],[2 1]),[7 9;6 4]) && ...
        isequal([B(3,2) B(2,1)],[7 4]))
    disp('【4.2　两个方向上的末项】')
    disp('>> A = [1 3; 2 6; 3 7];')
    A = [1 3; 2 6; 3 7];
    disp('>> A(2:end,2)')
    A(2:end,2)
    disp('>> A(2,end)')
    A(2,end)
    disp('>> A(2:end,2:end)')
    A(2:end,2:end)
    disp('>> A(end:-1:1,1)')
    A(end:-1:1,1)
    assert(isequal(A(2:end,2),[6;7],A(2:end,2:end)) && A(2,end)==6 && isequal(A(end:-1:1,1),[3;2;1]))
    disp('【4.2　按列编号】')
    disp('>> A = [1 3; 2 6; 3 7];')
    A = [1 3; 2 6; 3 7];
    disp('>> A(:)')
    A(:)
    disp('>> [A(5) A(2,2)]')
    [A(5) A(2,2)]
    disp('>> A([5 2 4])')
    A([5 2 4])
    assert(isequal(A(:),[1;2;3;3;6;7]) && A(5)==A(2,2) && isequal(A([5 2 4]),[6 2 3]))
    disp('【4.2　把第五项误当第五行】')
    disp('>> A(5,1)')
    try
        A(5,1)
        error('arrays:ExpectedIndexError','无效下标不应读取成功')
    catch problem
        assert(strcmp(problem.identifier,'MATLAB:badsubscript'))
        disp(problem.identifier)
        disp(problem.message)
    end
    disp('【4.2　末元素、末行与末列】')
    disp('>> A(end)')
    A(end)
    disp('>> A(end,:)')
    A(end,:)
    disp('>> A(:,end)')
    A(:,end)
    assert(A(end)==7 && isequal(A(end,:),[3 7]) && isequal(A(:,end),[3;6;7]))
    disp('【4.2　数值下标与结果方向】')
    disp('>> A = [1 3; 2 6; 3 7];')
    A = [1 3; 2 6; 3 7];
    disp('>> col = [3;6;7];')
    col = [3;6;7];
    disp('>> row = [3 6 7];')
    row = [3 6 7];
    disp('>> A([3 1])')
    A([3 1])
    disp('>> col([3 1])')
    col([3 1])
    disp('>> row([3 1])')
    row([3 1])
    disp('>> row([3;1])')
    row([3;1])
    disp('>> row(:)')
    row(:)
    assert(isequal(A([3 1]),[3 1]) && ...
        isequal(col([3 1]),[7;3]) && ...
        isequal(row([3 1]),row([3;1]),[7 3]) && ...
        isequal(row(:),col))
    disp('【4.2　逐行预测与残差】')
    disp('>> A = [1 3; 2 6; 3 7];')
    A = [1 3; 2 6; 3 7];
    disp('>> x = A(:,1);')
    x = A(:,1);
    disp('>> observed = A(:,2);')
    observed = A(:,2);
    disp('>> f = @(x) 2.*x + 1;')
    f = @(x) 2.*x + 1;
    disp('>> predicted = f(x)')
    predicted = f(x)
    disp('>> [size(observed) size(predicted)]')
    [size(observed) size(predicted)]
    disp('>> residual = observed - predicted')
    residual = observed - predicted
    assert(isequal(size(observed),size(predicted),[3 1]) && ...
        isequal(predicted,[3;5;7]) && ...
        isequal(residual,[0;1;0]))
    disp('【4.2　用逻辑列选整笔】')
    disp('>> offLine = residual ~= 0')
    offLine = residual ~= 0
    disp('>> suspect = A(offLine,:)')
    suspect = A(offLine,:)
    disp('>> A(offLine)')
    A(offLine)
    disp('>> A(offLine,2)')
    A(offLine,2)
    assert(islogical(offLine) && ...
        isequal(offLine,[false;true;false]) && ...
        isequal(suspect,[2 6]) && ...
        A(offLine)==2 && ...
        A(offLine,2)==6)
    disp('【4.2　把逻辑列换成数字】')
    disp('>> A(double(offLine),:)')
    try
        A(double(offLine),:)
        error('arrays:ExpectedIndexError','无效下标不应读取成功')
    catch problem
        assert(strcmp(problem.identifier,'MATLAB:badsubscript'))
        disp(problem.identifier)
        disp(problem.message)
    end
    disp('【4.2　重复读取第一行】')
    disp('>> A(2,:)')
    A(2,:)
    disp('>> A(offLine,:)')
    A(offLine,:)
    disp('>> A([1;1;1],:)')
    A([1;1;1],:)
    assert(isequal(A(2,:),A(offLine,:),[2 6]) && isequal(A([1;1;1],:),[1 3;1 3;1 3]))
    disp('【4.2　两侧容差和端点】')
    disp('>> r = [4.5 4.75 5.25 5.5] - 5')
    r = [4.5 4.75 5.25 5.5] - 5
    disp('>> outside = abs(r) > 0.25')
    outside = abs(r) > 0.25
    disp('>> r > 0.25')
    r > 0.25
    assert(isequal(r,[-0.5 -0.25 0.25 0.5]) && ...
        isequal(outside,[true false false true]) && ...
        isequal(r>0.25,[false false false true]))
    disp('【4.2　显示的差与实际比较】')
    disp('>> gap = 5.2 - 5')
    gap = 5.2 - 5
    disp('>> gap > 0.2')
    gap > 0.2
    disp('>> gap - 0.2')
    gap - 0.2
    assert(gap>0.2 && gap-0.2<eps(1))
    disp('【4.2　按原始刻度比较】')
    disp('>> d = [52 47 50 53] - 50')
    d = [52 47 50 53] - 50
    disp('>> abs(d) > 2')
    abs(d) > 2
    disp('>> d > 2')
    d > 2
    disp('>> d.*0.1')
    d.*0.1
    assert(isequal(d,[2 -3 0 3]) && ...
        isequal(abs(d)>2,[false true false true]) && ...
        isequal(d>2,[false false false true]))
    disp('【4.2　练习一　从下标找到原位置】')
    disp('>> B = [8 3; 4 6; 9 7];')
    B = [8 3; 4 6; 9 7];
    disp('>> B([2 1],[2 1])')
    B([2 1],[2 1])
    disp('>> B(end-1,end)')
    B(end-1,end)
    disp('>> B([5 1])')
    B([5 1])
    disp('>> B(2:end,1)')
    B(2:end,1)
    assert(isequal(B([2 1],[2 1]),[6 4;3 8]) && ...
        B(end-1,end)==6 && ...
        isequal(B([5 1]),[6 8]) && ...
        isequal(B(2:end,1),[4;9]))
    disp('【4.2　练习二　找回整笔记录】')
    disp('>> B = [8 3; 4 6; 9 7];')
    B = [8 3; 4 6; 9 7];
    disp('>> take = B(:,2) > 5;')
    take = B(:,2) > 5;
    disp('>> B(take)')
    B(take)
    disp('>> B(take,:)')
    B(take,:)
    assert(isequal(B(take),[4;9]) && isequal(B(take,:),[4 6;9 7]))
    disp('【4.2　练习三　复测报告】')
    disp('>> read_rows')
    read_rows
    assert(isequal(outside,[true;false;false;true]) && isequal(D,[4 8.5;1 3.25;3 7;2 5.5]))
end

function editing_check
    % 一页内沿用上一组的变量，按正文顺序核对改动前后的数据。
    format compact
    format short

    disp('【4.3　订正一格，保留原件】')
    disp('>> A = [1 3; 2 6; 3 7];')
    A = [1 3; 2 6; 3 7];
    disp('>> x = A(:,1);')
    x = A(:,1);
    disp('>> observed = A(:,2);')
    observed = A(:,2);
    disp('>> f = @(x) 2.*x + 1;')
    f = @(x) 2.*x + 1;
    disp('>> predicted = f(x);')
    predicted = f(x);
    disp('>> residual = observed - predicted;')
    residual = observed - predicted;
    disp('>> original = A;')
    original = A;
    disp('>> A(2,2) = 5;')
    A(2,2) = 5;
    disp('>> [original(2,2) A(2,2)]')
    [original(2,2) A(2,2)]
    disp('>> [observed predicted residual]')
    [observed predicted residual]
    assert(isequal(original,[1 3;2 6;3 7]) && isequal(A,[1 3;2 5;3 7]))
    assert(isequal([observed predicted residual],[3 3 0;6 5 1;7 7 0]))

    disp('【4.3　重新取列再算残差】')
    disp('>> residual = observed - predicted')
    residual = observed - predicted
    assert(isequal(residual,[0;1;0]))
    disp('>> observed = A(:,2);')
    observed = A(:,2);
    disp('>> residual = observed - predicted')
    residual = observed - predicted
    disp('>> [A(:,2) observed]')
    [A(:,2) observed]
    assert(isequal(observed,A(:,2),[3;5;7]) && isequal(residual,zeros(3,1)))

    disp('【4.3　改码后重算预测】')
    disp('>> A = original;')
    A = original;
    disp('>> A(2,1) = 4;')
    A(2,1) = 4;
    disp('>> observed = A(:,2);')
    observed = A(:,2);
    disp('>> [observed predicted observed-predicted]')
    [observed predicted observed-predicted]
    assert(isequal([observed predicted observed-predicted],[3 3 0;6 5 1;7 7 0]))
    disp('>> x = A(:,1);')
    x = A(:,1);
    disp('>> predicted = f(x);')
    predicted = f(x);
    disp('>> residual = observed - predicted;')
    residual = observed - predicted;
    disp('>> [x observed predicted residual]')
    [x observed predicted residual]
    assert(isequal([x observed predicted residual],[1 3 3 0;4 6 9 -3;3 7 7 0]))

    disp('【4.3　例 4.2　改一格与换一行】')
    disp('>> B = [1 1 2; 2 3 4; 3 5 6];')
    B = [1 1 2; 2 3 4; 3 5 6];
    disp('>> D = [1 2; 3 4; 5 6];')
    D = [1 2; 3 4; 5 6];
    disp('>> [(1:3).'' D]')
    [(1:3).' D]
    assert(isequal([(1:3).' D],B))
    disp('>> one = B;')
    one = B;
    disp('>> one(2,3) = 8;')
    one(2,3) = 8;
    disp('>> B(2,:) = [2 3 8]')
    B(2,:) = [2 3 8]
    disp('>> one(2,:)')
    one(2,:)
    assert(isequal(one,B,[1 1 2;2 3 8;3 5 6]))

    disp('【4.3　标量填充与整体替换】')
    disp('>> B = [1 1 2; 2 3 4; 3 5 6];')
    B = [1 1 2; 2 3 4; 3 5 6];
    disp('>> B(2,:) = 8')
    B(2,:) = 8
    disp('>> size(B)')
    size(B)
    assert(isequal(B,[1 1 2;8 8 8;3 5 6]))
    disp('>> B = 8')
    B = 8
    disp('>> size(B)')
    size(B)
    assert(isequal(B,8) && isequal(size(B),[1 1]))

    disp('【4.3　三个位置只给两个数】')
    disp('>> B = [1 1 2; 2 3 4; 3 5 6];')
    B = [1 1 2; 2 3 4; 3 5 6];
    disp('>> B(2,:) = [3 8]')
    try
        B(2,:) = [3 8]
        error('arrays:ExpectedWidthError','三列不能只填两个数')
    catch problem
        assert(strcmp(problem.identifier,'MATLAB:subsassigndimmismatch'))
        disp(problem.identifier)
        disp(problem.message)
    end
    assert(isequal(B,[1 1 2;2 3 4;3 5 6]))

    disp('【4.3　失败后核对原行并追加】')
    disp('>> B(2,:)')
    B(2,:)
    disp('>> B(2,:) = [2 3 8];')
    B(2,:) = [2 3 8];
    disp('>> B(end+1,:) = [4 7 9]')
    B(end+1,:) = [4 7 9]
    disp('>> size(B)')
    size(B)
    assert(isequal(B,[1 1 2;2 3 8;3 5 6;4 7 9]))

    disp('【4.3　置零与删除】')
    disp('>> Z = B;')
    Z = B;
    disp('>> Z(2,:) = 0;')
    Z(2,:) = 0;
    disp('>> B(2,:) = []')
    B(2,:) = []
    disp('>> [size(Z) size(B)]')
    [size(Z) size(B)]
    disp('>> Z(2,:)')
    Z(2,:)
    disp('>> B(2,1)')
    B(2,1)
    assert(isequal(Z,[1 1 2;0 0 0;3 5 6;4 7 9]))
    assert(isequal(B,[1 1 2;3 5 6;4 7 9]) && B(2,1)==3)

    disp('【4.3　实验 4.1　先读第四行】')
    disp('>> A = [1 2; 3 4; 5 6];')
    A = [1 2; 3 4; 5 6];
    disp('>> size(A)')
    size(A)
    disp('>> A(4,2)')
    try
        A(4,2)
        error('arrays:ExpectedIndexError','三行数据不能读取第四行')
    catch problem
        assert(strcmp(problem.identifier,'MATLAB:badsubscript'))
        disp(problem.identifier)
        disp(problem.message)
    end
    assert(isequal(A,[1 2;3 4;5 6]))

    disp('【4.3　写入第四行第二列】')
    disp('>> grow_array')
    grow_array
    assert(isequal(A,[1 2;3 4;5 6;0 9]) && isequal(last,[0 9]))
    assert(peak==9 && idx==4 && A(idx,1)==0)

    disp('【4.3　已有第四行时再次追加】')
    disp('>> A')
    A
    disp('>> A(idx,1)')
    A(idx,1)
    disp('>> A(end+1,:) = [7 9];')
    A(end+1,:) = [7 9];
    disp('>> [peak,idx] = max(A(:,2));')
    [peak,idx] = max(A(:,2));
    disp('>> A(4:5,:)')
    A(4:5,:)
    disp('>> [peak idx A(idx,1)]')
    [peak idx A(idx,1)]
    assert(isequal(A(4:5,:),[0 9;7 9]) && isequal([peak idx A(idx,1)],[9 4 0]))

    disp('【4.3　两条路径补全时刻】')
    disp('>> A = [1 2; 3 4; 5 6];')
    A = [1 2; 3 4; 5 6];
    disp('>> A(4,2) = 9;')
    A(4,2) = 9;
    disp('>> A(4,1) = 7;')
    A(4,1) = 7;
    disp('>> B = [1 2; 3 4; 5 6];')
    B = [1 2; 3 4; 5 6];
    disp('>> B(end+1,:) = [7 9];')
    B(end+1,:) = [7 9];
    disp('>> [A(end,:) B(end,:)]')
    [A(end,:) B(end,:)]
    disp('>> [peak,idx] = max(A(:,2));')
    [peak,idx] = max(A(:,2));
    disp('>> [peak idx A(idx,1)]')
    [peak idx A(idx,1)]
    assert(isequal(A,B,[1 2;3 4;5 6;7 9]) && isequal([peak idx A(idx,1)],[9 4 7]))

    disp('【4.3　接例 2.5，保留合法的零】')
    disp('>> decoded = [-1 0 2.5 255 256];')
    decoded = [-1 0 2.5 255 256];
    disp('>> inRange = (decoded >= 0) & (decoded <= 255)')
    inRange = (decoded >= 0) & (decoded <= 255)
    disp('>> whole = decoded == fix(decoded)')
    whole = decoded == fix(decoded)
    disp('>> valid = inRange & whole')
    valid = inRange & whole
    disp('>> decoded(valid)')
    decoded(valid)
    disp('>> decoded([2 4])')
    decoded([2 4])
    assert(isequal(inRange,[false true true true false]) && ...
        isequal(whole,[true true false true true]))
    assert(islogical(valid) && isequal(find(valid),[2 4]) && ...
        isequal(decoded(valid),decoded([2 4]),[0 255]))

    disp('【4.3　标记与筛选】')
    disp('>> tagged = decoded;')
    tagged = decoded;
    disp('>> tagged(~valid) = -1;')
    tagged(~valid) = -1;
    disp('>> kept = decoded(valid);')
    kept = decoded(valid);
    disp('>> decoded')
    decoded
    disp('>> tagged')
    tagged
    disp('>> kept')
    kept
    disp('>> [size(tagged) size(kept)]')
    [size(tagged) size(kept)]
    assert(isequal(decoded,[-1 0 2.5 255 256]))
    assert(isequal(tagged,[-1 0 -1 255 -1]) && isequal(kept,[0 255]))

    disp('【4.3　第三帧和第三秒】')
    disp('>> D = [0 1; 1 3; 2 -1; 3 5; 5 7]')
    D = [0 1; 1 3; 2 -1; 3 5; 5 7]
    disp('>> thirdFrame = D(3,2)')
    thirdFrame = D(3,2)
    disp('>> atThree = D(D(:,1)==3,2)')
    atThree = D(D(:,1)==3,2)
    disp('>> size(D(D(:,1)==4,2))')
    size(D(D(:,1)==4,2))
    assert(thirdFrame==-1 && isequal(atThree,5) && isequal(size(D(D(:,1)==4,2)),[0 1]))

    disp('【4.3　同一秒有两帧】')
    disp('>> E = D;')
    E = D;
    disp('>> E(end+1,:) = [5 8];')
    E(end+1,:) = [5 8];
    disp('>> atFive = E(E(:,1)==5,2)')
    atFive = E(E(:,1)==5,2)
    disp('>> size(atFive)')
    size(atFive)
    disp('>> E(E(:,1)==5,:)')
    E(E(:,1)==5,:)
    assert(isequal(atFive,[7;8]) && isequal(E(E(:,1)==5,:),[5 7;5 8]))
    assert(isequal(D,[0 1;1 3;2 -1;3 5;5 7]))

    disp('【4.3　非零位置与有效位置】')
    disp('>> v = [0 -1 7];')
    v = [0 -1 7];
    disp('>> find(v)')
    find(v)
    disp('>> find(v ~= -1)')
    find(v ~= -1)
    disp('>> c = [0; -1; 7];')
    c = [0; -1; 7];
    disp('>> find(c ~= -1)')
    find(c ~= -1)
    assert(isequal(find(v),[2 3]) && isequal(find(v~=-1),[1 3]) && isequal(find(c~=-1),[1;3]))

    disp('【4.3　从筛选结果回查原行】')
    disp('>> D = [0 1; 1 3; 2 -1; 3 5; 5 7];')
    D = [0 1; 1 3; 2 -1; 3 5; 5 7];
    disp('>> ok = D(:,2) ~= -1;')
    ok = D(:,2) ~= -1;
    disp('>> id = find(ok);')
    id = find(ok);
    disp('>> good = D(ok,:);')
    good = D(ok,:);
    disp('>> [id good]')
    [id good]
    disp('>> good(3,:)')
    good(3,:)
    disp('>> D(id(3),:)')
    D(id(3),:)
    assert(isequal([id good],[1 0 1;2 1 3;4 3 5;5 5 7]))
    assert(isequal(good(3,:),D(id(3),:),[3 5]))

    disp('【4.3　第一帧的码改成零】')
    disp('>> D(1,2) = 0;')
    D(1,2) = 0;
    disp('>> find(D(:,2) > 0)')
    find(D(:,2) > 0)
    disp('>> id = find(D(:,2) ~= -1)')
    id = find(D(:,2) ~= -1)
    disp('>> D(id(1),:)')
    D(id(1),:)
    assert(isequal(find(D(:,2)>0),[2;4;5]) && isequal(id,[1;2;4;5]))
    assert(isequal(D(id(1),:),[0 0]))

    disp('【4.3　时刻变了，旧条件还在】')
    disp('>> probe = [0 4; 1 5; 3 7];')
    probe = [0 4; 1 5; 3 7];
    disp('>> keep = probe(:,1) >= 1;')
    keep = probe(:,1) >= 1;
    assert(isequal(probe(keep,:),[1 5;3 7]))
    disp('>> probe(2,1) = 0.5;')
    probe(2,1) = 0.5;
    disp('>> [keep (probe(:,1) >= 1)]')
    [keep (probe(:,1) >= 1)]
    disp('>> probe(keep,:)')
    probe(keep,:)
    disp('>> probe(probe(:,1) >= 1,:)')
    probe(probe(:,1) >= 1,:)
    assert(isequal(keep,[false;true;true]) && isequal(probe(:,1)>=1,[false;false;true]))
    assert(isequal(probe(keep,:),[0.5 5;3 7]) && isequal(probe(probe(:,1)>=1,:),[3 7]))

    disp('【4.3　练习一　删除再追加】')
    disp('>> B = [7 1 3; 8 4 6; 9 7 2];')
    B = [7 1 3; 8 4 6; 9 7 2];
    disp('>> old = B;')
    old = B;
    disp('>> B(2,:) = [];')
    B(2,:) = [];
    disp('>> B(end+1,:) = [10 8 5];')
    B(end+1,:) = [10 8 5];
    disp('>> B')
    B
    disp('>> [old(2,1) B(2,1)]')
    [old(2,1) B(2,1)]
    disp('>> B(end,2)')
    B(end,2)
    assert(isequal(old,[7 1 3;8 4 6;9 7 2]) && isequal(B,[7 1 3;9 7 2;10 8 5]))
    assert(isequal([old(2,1) B(2,1) B(end,2)],[8 9 8]))

    disp('【4.3　练习二　找回峰值时刻】')
    disp('>> D = [0 -1; 2 0; 4 8; 6 5];')
    D = [0 -1; 2 0; 4 8; 6 5];
    disp('>> ok = D(:,2) ~= -1;')
    ok = D(:,2) ~= -1;
    disp('>> good = D(ok,:);')
    good = D(ok,:);
    disp('>> [peak,k] = max(good(:,2));')
    [peak,k] = max(good(:,2));
    disp('>> id = find(ok);')
    id = find(ok);
    disp('>> [peak k D(k,1)]')
    [peak k D(k,1)]
    disp('>> [peak id(k) good(k,1)]')
    [peak id(k) good(k,1)]
    assert(isequal([peak k D(k,1)],[8 2 2]) && isequal([peak id(k) good(k,1)],[8 3 4]))
    assert(isequal(good(k,:),D(id(k),:)))

    disp('【4.3　练习三　订正后的报告】')
    % 先声明脚本输出，避免函数中的断言把 report 解析成同名函数。
    report = [];
    disp('>> report_frames')
    report_frames
    assert(isequal(D,[1 8;2 0;3 9;3 -1;5 4]) && isequal(work,[1 8;3 0;3 9;3 -1;5 4]))
    assert(isequal(take,[false;true;true;false;false]) && isequal(report,[2 3 0;3 3 9]))
end

function array_check(root)
    cd(fullfile(root,'arrays','examples'))
    construction_check
    [A,predicted,residual] = indexing_check;
    assert(isequal(A,[1 3;2 6;3 7]) && isequal(predicted,[3;5;7]) && isequal(residual,[0;1;0]))
    editing_check
    disp('【按列填入相同的十个数，先指定两行与直接指定两列】')
    disp('>> raw = [0 1 1 3 2 -1 3 5 5 7]; pairs = reshape(raw,2,[])')
    disp(">> D = pairs.', wrong = reshape(raw,[],2)")
    raw = [0 1 1 3 2 -1 3 5 5 7];
    pairs = reshape(raw,2,[])
    D = pairs.'
    wrong = reshape(raw,[],2)
    assert(isequal(D,[0 1;1 3;2 -1;3 5;5 7]))
    assert(isequal(wrong,[0 -1;1 3;1 5;3 5;2 7]))
    disp('【三个点相减，方向不一致时检查结果的大小】')
    disp(">> actual = [5;5;5]; expected = [5 5 5]; size(actual-expected), size(actual-expected.')")
    actual = [5;5;5]; expected = [5 5 5];
    size(actual-expected)
    size(actual-expected.')
    assert(isequal(size(actual-expected),[3 3]) && isequal(size(actual-expected.'),[3 1]))
    disp('>> [5;6;7] - [5 6 7]')
    [5;6;7] - [5 6 7]
    assert(isequal(ans,[0 -1 -2;1 0 -1;2 1 0]))
    disp('【沿第 1 维和第 2 维分别取平均值和最大值】')
    disp('>> U = [10 12;20 22;30 32;40 42]; mean(U,1), mean(U,2), max(U,[],1), max(U,[],2)')
    U = [10 12;20 22;30 32;40 42];
    mean(U,1)
    mean(U,2)
    max(U,[],1)
    max(U,[],2)
    assert(isequal(mean(U,1),[25 27]) && isequal(mean(U,2),[11;21;31;41]))
    assert(isequal(max(U,[],1),[40 42]) && isequal(max(U,[],2),[12;22;32;42]))
    disp('【按帧重排，三列分别为原帧号、时刻（秒）和码值】')
    disp('>> packet_rows')
    packet_rows
    assert(isequal(validRows,[1 0 1;2 1 3;4 3 5;5 5 7]))
    assert(isequal(faultRows,[3 2 -1]))
end

function program_check(root)
    cd(fullfile(root,'programming','examples'))
    disp('【循环逐个计算非负部分】')
    disp('>> x = [-2 0 3]; y = zeros(size(x));')
    disp('>> for k = 1:numel(x), if x(k) < 0, y(k) = 0; else, y(k) = x(k); end, end')
    disp('>> y')
    x = [-2 0 3];
    y = zeros(size(x));
    for k = 1:numel(x)
        if x(k) < 0
            y(k) = 0;
        else
            y(k) = x(k);
        end
    end
    y
    disp('【每次翻倍，直到第一个不小于 10 的数】')
    disp('>> n = 1; while n < 10, n = 2*n; end, n')
    n = 1;
    while n < 10
        n = 2*n;
    end
    n
    assert(n==16)
    disp('【改为调用函数求非负部分，函数定义见 P05】')
    disp('>> a = [-2 0 3]; b = positive_part(a), positive_part(-5)')
    a = [-2 0 3];
    b = positive_part(a)
    positive_part(-5)
    assert(isequal(y,[0 0 3]) && isequal(y,b) && positive_part(-5)==0)

    disp('【两个输入、两个输出，比较调用者的 n 和有效帧数】')
    disp('>> seconds = [0;1;2;3;5]; codes = [1;3;-1;5;7]; n = 99;')
    disp('>> [lastRow,validCount] = tail_frame(seconds,codes), n')
    seconds = [0;1;2;3;5]; codes = [1;3;-1;5;7]; n = 99;
    [lastRow,validCount] = tail_frame(seconds,codes)
    n
    assert(isequal(lastRow,[5 7]) && validCount==4 && n==99)
    cd(fullfile(root,'programming','examples'))
    disp('【按接收顺序计数，先删故障帧会改变首报时刻（秒）】')
    disp('>> t = [0;1;2;3;5]; c = [1;3;-1;5;7]; [alarmTime,streak] = first_alarm(t,c)')
    t = [0;1;2;3;5]; c = [1;3;-1;5;7];
    [alarmTime,streak] = first_alarm(t,c)
    disp('>> ok = c ~= -1; [early,shortHistory] = first_alarm(t(ok),c(ok))')
    ok = c ~= -1;
    [early,shortHistory] = first_alarm(t(ok),c(ok))
    assert(alarmTime==5 && isequal(streak,[0;1;0;1;2]))
    assert(early==3 && isequal(shortHistory,[0;1;2;3]))
    disp('【短路判断跳过空向量索引，再检查首项恰好达到门限的向量】')
    disp('>> v = []; hasHit = ~isempty(v) && v(1) >= 3')
    v = [];
    hasHit = ~isempty(v) && v(1) >= 3
    assert(~hasHit)
    disp('>> v = [3;1]; hasHit = ~isempty(v) && v(1) >= 3')
    v = [3;1];
    hasHit = ~isempty(v) && v(1) >= 3
    assert(hasHit)
    disp('【两次数到 2，只保留第一次报警的时刻（秒）】')
    disp('>> [alarmTime,streak] = first_alarm([0;1;2;3;4],[3;4;-1;5;6])')
    [alarmTime,streak] = first_alarm([0;1;2;3;4],[3;4;-1;5;6])
    assert(alarmTime==1 && isequal(streak,[1;2;0;1;2]))

    cd(fullfile(root,'programming','examples'))
    disp('【全部故障时取末行会怎样，再试能处理空包的函数】')
    disp('>> [~,n1] = tail_frame([0;1],[-1;-1])')
    try
        [~,n1] = tail_frame([0;1],[-1;-1]); %#ok<ASGLU>
        error('空表取末行应报错')
    catch ex
        assert(strcmp(ex.identifier,'MATLAB:badsubscript'))
        fprintf('预期报错  %s\n%s\n',ex.identifier,ex.message)
    end
    disp('>> [row0,n0] = last_valid(zeros(0,2))')
    [row0,n0] = last_valid(zeros(0,2))
    assert(isequal(size(row0),[0 2]) && n0==0)
    disp('>> [row1,n1] = last_valid([0 -1;1 -1])')
    [row1,n1] = last_valid([0 -1;1 -1])
    assert(isequal(size(row1),[0 2]) && n1==0)
    disp('>> [row2,n2] = last_valid([0 0;1 -1])')
    [row2,n2] = last_valid([0 0;1 -1])
    assert(isequal(row2,[0 0]) && n2==1)
    disp('【编程练习 3，只取有效条数，再把第三个码改成小数】')
    disp('>> D = [0 0;2 -1;4 3]; [~,n] = last_valid(D)')
    D = [0 0;2 -1;4 3];
    [~,n] = last_valid(D)
    assert(n==2)
    disp('>> D(3,2) = 3.5; [~,n] = last_valid(D)')
    D(3,2) = 3.5;
    try
        [~,n] = last_valid(D);
        error('未拒绝小数码')
    catch ex
        assert(contains(ex.message,'码值必须为 -1 或非负整数'))
        fprintf('预期报错  %s\n',ex.message)
    end
end

% P05 正文中由读者自行保存的两份函数，第二份刻意保留空输入反例。
function y = positive_part(x)
    y = max(x,0);
end

function [row,n] = tail_frame(t,c)
    ok = c ~= -1;
    rows = [t(ok) c(ok)];
    n = size(rows,1);
    row = rows(end,:);
end

function graphics_check(root)
    cd(fullfile(root,'graphics','examples'))
    disp('【抛物线的五个点，对照折线中点与公式值】')
    disp(">> x = -2:2; y = x.^2; figure; p = plot(x,y,'-o'); [p.XData; p.YData]")
    x = -2:2; y = x.^2;
    coarse = figure;
    closeCoarse = onCleanup(@() close(coarse)); %#ok<NASGU>
    p = plot(x,y,'-o');
    [p.XData; p.YData]
    assert(isequal(p.XData,-2:2) && isequal(p.YData,[4 1 0 1 4]))
    disp(">> [p.XData(3) p.YData(3)]")
    [p.XData(3) p.YData(3)]
    disp(">> p = plot(y,'-o'); [p.XData(3) p.YData(3)]")
    p = plot(y,'-o');
    [p.XData(3) p.YData(3)]
    assert(isequal(p.XData,1:5) && p.YData(3)==0)
    disp('>> [interp1(x,y,0.5) 0.5^2]')
    [interp1(x,y,0.5) 0.5^2]
    assert(interp1(x,y,0.5)==0.5 && 0.5^2==0.25)
    disp(">> x = -2:0.1:2; y = x.^2; figure; p = plot(x,y,'-'); numel(p.XData)")
    x = -2:0.1:2; y = x.^2;
    fine = figure;
    closeFine = onCleanup(@() close(fine)); %#ok<NASGU>
    p = plot(x,y,'-');
    numel(p.XData)
    disp('>> [x(26) y(26)]')
    [x(26) y(26)]
    assert(numel(p.XData)==41 && p.XData(26)==0.5 && p.YData(26)==0.25)
    disp('>> compare_steps; [line_y true_y]')
    compare_steps
    [line_y true_y]
    assert(isequal([line_y true_y],[0.5 0.25]) && numel(p1.XData)==5 && numel(p2.XData)==41)
    assert(~any(p1.XData==mid_x) && isequal(p2.YData(p2.XData==mid_x),true_y))
    assert(isequal(gap.XData,[mid_x mid_x]) && isequal(gap.YData,[line_y true_y]))
    % 数值正确也可能画错坐标轴。核对原点、两个正向箭头和轴名的位置。
    assert(strcmp(ax.XAxisLocation,'origin') && strcmp(ax.YAxisLocation,'origin'))
    assert(strcmp(ax.XDir,'normal') && strcmp(ax.YDir,'normal'))
    assert(strcmp(xHead.Marker,'>') && xHead.XData==ax.XLim(2) && xHead.YData==0)
    assert(strcmp(yHead.Marker,'^') && yHead.XData==0 && yHead.YData==ax.YLim(2))
    assert(strcmp(ax.XLabel.String,'x') && ax.XLabel.Position(1)>xHead.XData)
    assert(strcmp(ax.YLabel.String,'y') && ax.YLabel.Position(2)==yHead.YData && ax.YLabel.Rotation==0)
    close(F)

    disp('【只给有效码时横坐标是序号，传入时刻后才是秒】')
    disp('>> t = [0;1;2;3;5]; c = [1;3;-1;5;7]; ok = c ~= -1; tv = t(ok); cv = c(ok);')
    t = [0;1;2;3;5]; c = [1;3;-1;5;7]; ok = c ~= -1; tv = t(ok); cv = c(ok);
    disp(">> figure; p = plot(cv,'o'); [p.XData(:) p.YData(:)]")
    codes = figure;
    closeCodes = onCleanup(@() close(codes)); %#ok<NASGU>
    p = plot(cv,'o');
    [p.XData(:) p.YData(:)]
    assert(isequal([p.XData(:) p.YData(:)],[1 1;2 3;3 5;4 7]))
    disp(">> p = plot(tv,cv,'o','MarkerSize',10); drawn = [p.XData(:) p.YData(:)]")
    p = plot(tv,cv,'o','MarkerSize',10);
    drawn = [p.XData(:) p.YData(:)]
    assert(isequal(drawn,[tv cv]) && isequal(drawn,[0 1;1 3;3 5;5 7]))

    disp('【散点和估计线分别读回，横坐标为秒，纵坐标为 mA】')
    disp('>> plot_samples')
    plot_samples
    closeSamples = onCleanup(@() close(F)); %#ok<NASGU>
    disp('>> [samples.XData(:) samples.YData(:)]')
    [samples.XData(:) samples.YData(:)]
    assert(isequal([samples.XData(:) samples.YData(:)],[0 0;1 1;3 2;5 3]))
    disp('>> [lineEst.XData(:) lineEst.YData(:)]')
    [lineEst.XData(:) lineEst.YData(:)]
    assert(isequal(lineEst.YData(:),[0;1;1.5;2;2.5;3]))
    assert(isnan(interp1(tv,im,6,'linear')))
    disp('>> observed = nan(size(step_s)); observed(tv+1) = im; [step_s observed]')
    observed = nan(size(step_s));
    observed(tv+1) = im;
    [step_s observed]
    assert(isequaln(observed,[0;1;NaN;2;NaN;3]))

    disp('【先读小网格，列对应电阻（kΩ），行对应电压（V）】')
    disp('>> R = [1 2 4]; U = [0 2 3]; [RR,UU] = meshgrid(R,U); RR, UU')
    R = [1 2 4]; U = [0 2 3]; [RR,UU] = meshgrid(R,U);
    RR
    UU
    assert(isequal(RR,repmat(R,3,1)) && isequal(UU,repmat(U.',1,3)))
    disp('>> P = UU.^2 ./ RR')
    P = UU.^2 ./ RR
    disp('>> [RR(3,2) UU(3,2) P(3,2)], [RR(2,3) UU(2,3) P(2,3)]')
    [RR(3,2) UU(3,2) P(3,2)]
    [RR(2,3) UU(2,3) P(2,3)]
    assert(P(3,2)==4.5 && P(2,3)==1)
    disp('【再读加密的功率曲面，在 2 kΩ、3 V 处查功率，单位 mW】')
    disp('>> load_surface; size(P), [RR(61,21) UU(61,21) P(61,21)]')
    load_surface
    closeSurface = onCleanup(@() close(F)); %#ok<NASGU>
    size(P)
    [RR(61,21) UU(61,21) P(61,21)]
    assert(isequal(size(P),[81 61]) && RR(61,21)==2 && UU(61,21)==3 && P(61,21)==4.5)
    disp('【检查两个坐标轴的刻度字号，从 18 磅放大到 20 磅】')
    disp('>> [ax3.FontSize ax2.FontSize]')
    [ax3.FontSize ax2.FontSize]
    assert(isequal(ans,[18 18]))
    disp(">> set([ax3 ax2],'FontSize',20); [ax3.FontSize ax2.FontSize]")
    set([ax3 ax2],'FontSize',20)
    [ax3.FontSize ax2.FontSize]
    assert(isequal(ans,[20 20]))
    disp('【以 120 dpi 导出 16 × 9 英寸图，重读 PNG 宽和高，单位像素】')
    disp(">> F.PaperUnits = 'inches'; F.PaperPosition = [0 0 16 9]; F.PaperSize = [16 9];")
    disp(">> out = [tempname '.png']; print(F,out,'-dpng','-r120')")
    F.PaperUnits = 'inches';
    F.PaperPosition = [0 0 16 9];
    F.PaperSize = [16 9];
    out = [tempname '.png'];
    print(F,out,'-dpng','-r120')
    cleanup = onCleanup(@() delete(out)); %#ok<NASGU>
    disp('>> info = imfinfo(out); [info.Width info.Height]')
    check_canvas(out)

    disp('【练习，末段时长和线性插值】')
    disp('>> i = [1 3 2]; diff(i)./diff([0 1 2]), diff(i)./diff([0 1 5])')
    i = [1 3 2];
    diff(i)./diff([0 1 2])
    diff(i)./diff([0 1 5])
    assert(isequal(diff(i)./diff([0 1 5]),[2 -0.25]))
    disp('>> t = [0;2;5]; c = [1;-1;7]; ok = c ~= -1; tv = t(ok); cv = c(ok); [tv cv]')
    t = [0;2;5]; c = [1;-1;7]; ok = c ~= -1; tv = t(ok); cv = c(ok);
    [tv cv]
    assert(isequal([tv cv],[0 1;5 7]))
    disp('>> im = 0.5*(cv-1);')
    im = 0.5*(cv-1);
    disp(">> estimate_mA = interp1(tv,im,2,'linear')")
    estimate_mA = interp1(tv,im,2,'linear')
    assert(abs(estimate_mA-1.2)<1e-12)
end

function data_check(root)
    cd(fullfile(root,'data','examples'))
    disp('【把三行坐标写进 CSV，再从文件读回】')
    disp(">> A = [0 1;1 3;2 5]; file = [tempname '.csv']; writematrix(A,file); type(file)")
    A = [0 1;1 3;2 5]; file = [tempname '.csv'];
    writematrix(A,file)
    cleanup = onCleanup(@() delete(file)); %#ok<NASGU>
    type(file)
    disp('>> B = readmatrix(file); isequal(A,B)')
    B = readmatrix(file);
    isequal(A,B)
    disp('>> x = B(:,1); y = B(:,2); y - (2*x + 1)')
    x = B(:,1); y = B(:,2);
    y - (2*x + 1)
    assert(isequal(A,B) && isequal(y,2*x+1))
    disp('>> B(2,2) = 4; y(2), y = B(:,2); y - (2*x + 1)')
    B(2,2) = 4;
    y(2)
    assert(y(2)==3)
    y = B(:,2);
    y - (2*x + 1)
    assert(isequal(y-(2*x+1),[0;1;0]) && isequal(readmatrix(file),A))

    disp('【读入同一份 CSV，比较表、数值行和按名称取出的列】')
    disp(">> M = readmatrix('frames.csv','NumHeaderLines',1), T = readtable('frames.csv')")
    M = readmatrix('frames.csv','NumHeaderLines',1)
    T = readtable('frames.csv')
    disp('>> T(3,:), T{3,:}, T.code')
    T(3,:)
    T{3,:}
    T.code
    assert(istable(T(3,:)) && isequal(T{3,:},[2 -1]) && isequal(T{:,:},M))
    disp(">> S = readmatrix('serial.txt','Delimiter',';','NumHeaderLines',0);")
    S = readmatrix('serial.txt','Delimiter',';','NumHeaderLines',0);
    disp('>> S(end,:), serial_s = [S(:,1)/1000 S(:,2)]; isequal(serial_s,M)')
    S(end,:)
    serial_s = [S(:,1)/1000 S(:,2)];
    isequal(serial_s,M)
    assert(isequal(serial_s,M))

    disp('【时间差、缺帧与故障，另检查重复时刻】')
    disp(">> t = T.time_s; c = T.code; planned = (0:5)'; dt = diff(t)")
    t = T.time_s; c = T.code; planned = (0:5)';
    dt = diff(t)
    disp('>> missing_s = setdiff(planned,t), bad_s = t(c == -1)')
    missing_s = setdiff(planned,t)
    bad_s = t(c == -1)
    assert(isequal(dt,[1;1;1;2]) && missing_s==4 && bad_s==2)
    disp('>> trial = T; trial.time_s(4) = 2; diff(trial.time_s), setdiff(planned,trial.time_s)')
    trial = T;
    trial.time_s(4) = 2;
    diff(trial.time_s)
    setdiff(planned,trial.time_s)
    assert(isequal(diff(trial.time_s),[1;1;0;3]) && isequal(setdiff(planned,trial.time_s),[3;4]))
    disp('>> clean_frames(trial)')
    try
        clean_frames(trial);
        error('重复时刻应被拒绝')
    catch ex
        assert(strcmp(ex.identifier,'frames:Order'))
        fprintf('预期报错  %s  %s\n',ex.identifier,ex.message)
    end
    disp('【时间递增，仍有计划内缺帧和计划外时刻】')
    disp('>> trial = T; trial.time_s(end) = 5.5; t = trial.time_s;')
    trial = T; trial.time_s(end) = 5.5; t = trial.time_s;
    disp('>> all(diff(t)>0), setdiff(planned,t), setdiff(t,planned)')
    all(diff(t)>0)
    setdiff(planned,t)
    setdiff(t,planned)
    assert(all(diff(t)>0) && isequal(setdiff(planned,t),[4;5]) && isequal(setdiff(t,planned),5.5))
    disp('>> t = T.time_s;')
    t = T.time_s;
    assert(isequal(t,[0;1;2;3;5]))
    disp('【区分正常码、已知故障码与未知值】')
    disp('>> trial = T; trial.code(2) = NaN; x = trial.code;')
    trial = T; trial.code(2) = NaN; x = trial.code;
    disp('>> normal = isfinite(x) & (x == fix(x)) & (x >= 1) & (x <= 7);')
    normal = isfinite(x) & (x == fix(x)) & (x >= 1) & (x <= 7);
    disp('>> known = normal | (x == -1); [normal known ~known], trial(~known,:)')
    known = normal | (x == -1);
    [normal known ~known]
    trial(~known,:)
    assert(isequal(normal,logical([1;0;0;1;1])) && isequal(known,logical([1;0;1;1;1])))
    disp('>> clean_frames(trial)')
    try
        clean_frames(trial);
        error('缺失码应被拒绝')
    catch ex
        assert(strcmp(ex.identifier,'frames:Code'))
        fprintf('预期报错  %s  %s\n',ex.identifier,ex.message)
    end

    disp('【按行筛选并核对故障秒、缺帧秒和有效记录】')
    disp('>> ok = T.code ~= -1; chosen = T(ok,:); chosen.current_mA = 0.5*(chosen.code-1);')
    ok = T.code ~= -1; chosen = T(ok,:); chosen.current_mA = 0.5*(chosen.code-1);
    disp('>> [valid,bad_s,missing_s] = clean_frames(T); isequal(chosen,valid)')
    [valid,bad_s,missing_s] = clean_frames(T);
    isequal(chosen,valid)
    assert(isequal(chosen,valid) && bad_s==2 && missing_s==4)
    disp('>> import_log')
    import_log
    assert(isequal(valid{:,:},[0 1 0;1 3 1;3 5 2;5 7 3]))
    assert(bad_s==2 && missing_s==4 && isequal(valid,clean_frames(T)))
    disp('【所有实收帧均报告故障时，空表与零电流不同】')
    disp('>> trial = T; trial.code(:) = -1; [emptyValid,badAll,missingAll] = clean_frames(trial);')
    disp('>> [height(emptyValid) numel(badAll) numel(missingAll)]')
    trial = T;
    trial.code(:) = -1;
    [emptyValid,badAll,missingAll] = clean_frames(trial);
    [height(emptyValid) numel(badAll) numel(missingAll)]
    assert(isempty(emptyValid) && isequal(badAll,T.time_s) && missingAll==4)

    disp('【核对串口文本、CSV、Excel 与问题清单】')
    disp('>> [valid,out] = recover_log();')
    report = evalc('[valid,out] = recover_log();');
    removeReport = onCleanup(@() remove_outputs(out, ...
        {'records.xlsx','valid.csv','issues.csv'})); %#ok<NASGU>
    disp(strrep(report,out,'（本次临时目录）'))
    assert(isequal(valid{:,:},[0 1 0;1 3 1;3 5 2;5 7 3]))
    disp(">> back = readtable(fullfile(out,'valid.csv')); sourceCode = T.code(T.time_s==3)")
    back = readtable(fullfile(out,'valid.csv'));
    sourceCode = T.code(T.time_s==3)
    disp('>> saved = back.current_mA(back.time_s==3)')
    saved = back.current_mA(back.time_s==3)
    assert(sourceCode==5 && saved==2)
    disp(">> typeFile = fullfile(out,'issues.csv'); type(typeFile)")
    typeFile = fullfile(out,'issues.csv');
    type(typeFile)
    disp(">> issues = readtable(fullfile(out,'issues.csv'),'TextType','string')")
    issues = readtable(fullfile(out,'issues.csv'),'TextType','string')
    assert(isequal(issues.reason,["invalid";"missing"]) && isequal(issues.time_s,[2;4]))

    disp('【练习，末行一致仍有错位，再换一组原始码】')
    disp('>> trial = serial_s; trial(3,2) = 5; isequal(trial(end,:),M(end,:)), isequal(trial,M)')
    trial = serial_s; trial(3,2) = 5;
    isequal(trial(end,:),M(end,:))
    isequal(trial,M)
    disp('>> M(trial(:,2)~=M(:,2),1)')
    M(trial(:,2)~=M(:,2),1)
    assert(isequal(trial(end,:),M(end,:)) && isequal(M(trial(:,2)~=M(:,2),1),2))
    disp('>> ms = [0;1000;2000;3000;5000]; raw = [1;4;3;-1;7];')
    ms = [0;1000;2000;3000;5000]; raw = [1;4;3;-1;7];
    disp(">> newT = table(ms/1000,raw,'VariableNames',{'time_s','code'});")
    newT = table(ms/1000,raw,'VariableNames',{'time_s','code'});
    disp('>> [newValid,newBad,newMissing] = clean_frames(newT)')
    [newValid,newBad,newMissing] = clean_frames(newT)
    assert(isequal(newValid.current_mA,[0;1.5;1;3]) && newBad==3 && newMissing==4)
end

function handoff_check(root)
    cd(fullfile(root,'alarm','examples'))
    names = {'raw.csv','missing.xlsx','changed.csv','alarms.png'};
    disp('【逐对判断，先对照甲、乙、丙首对读数，再运行文件版】')
    rows = {[0 5;1 -1;2 6],[0 5;2 6],[0 5;1 5;2 6],[0 4;1 5;2 5],[2 6]};
    expected = [NaN NaN 1 2 NaN];
    calculated = nan(size(expected));
    for j = 1:numel(rows)
        t = rows{j}(:,1);
        c = rows{j}(:,2);
        bad = t(c == -1);
        missing = setdiff((0:2)',t);
        ok = c ~= -1;
        tv = t(ok);
        im = 0.5*c(ok);
        if j==1
            assert(bad==1 && isempty(missing))
        elseif j==2
            assert(isempty(bad) && missing==1)
        end
        if j<=3
            fprintf('>> t = %s; c = %s; ok = c ~= -1; tv = t(ok); im = 0.5*c(ok); [tv im]\n', ...
                mat2str(t),mat2str(c))
            [tv im]
            disp('>> k = 2; [tv(k)-tv(k-1)==1 im(k-1)>=2.5 im(k)>=2.5]')
            k = 2;
            [tv(k)-tv(k-1)==1 im(k-1)>=2.5 im(k)>=2.5]
        end
        first = NaN;
        for k = 2:numel(tv)
            if tv(k)-tv(k-1)==1 && im(k-1)>=2.5 && im(k)>=2.5
                first = tv(k);
                break
            end
        end
        calculated(j) = first;
        assert(isequaln(first,expected(j)))
        if j<=3
            disp('运行正文中的循环后查看 first')
            first
        end
    end
    disp('【甲为故障帧，乙为缺帧，丙第 1 秒的码为 5，电流为 2.5 mA】')
    disp('>> [first_s,out,F] = alarm_handoff();')
    summary = evalc('[first_s,out,F] = alarm_handoff();');
    removeFirst = onCleanup(@() remove_outputs(out,names)); %#ok<NASGU>
    closeFirst = onCleanup(@() close(F)); %#ok<NASGU>
    disp(strrep(summary,out,'（第一次临时目录）'))
    disp('>> first_s')
    first_s
    assert(isequaln(first_s,[NaN NaN 1]))
    disp(">> info = imfinfo(fullfile(out,'alarms.png')); [info.Width info.Height]")
    check_canvas(fullfile(out,'alarms.png'))

    disp('【只改丙第 1 秒的码为 4，电流降为 2 mA】')
    disp('>> [changed_s,changedDir,changedFig] = alarm_handoff(4);')
    summary = evalc('[changed_s,changedDir,changedFig] = alarm_handoff(4);');
    removeChanged = onCleanup(@() remove_outputs(changedDir,names)); %#ok<NASGU>
    closeChanged = onCleanup(@() close(changedFig)); %#ok<NASGU>
    disp(strrep(summary,changedDir,'（第二次临时目录）'))
    disp('>> first_s, changed_s, all(isnan(changed_s))')
    first_s
    changed_s
    all(isnan(changed_s))
    assert(isequaln(changed_s,[NaN NaN NaN]) && isequaln(first_s,[NaN NaN 1]))
    disp(">> info = imfinfo(fullfile(changedDir,'alarms.png')); [info.Width info.Height]")
    check_canvas(fullfile(changedDir,'alarms.png'))
    disp('【独立脚本另换输入，首对未达标，下一对达标。只剩末点时未报警】')
    disp('依次对 [0 4;1 5;2 5] 和 [2 6] 运行正文中的判定循环，首报时刻为')
    calculated(4:5)
end

function check_canvas(file)
    info = imfinfo(file);
    [info.Width info.Height]
    assert(isequal([info.Width info.Height],[1920 1080]))
end

function remove_outputs(folder,names)
% 仅清理本次示例生成的已知文件，不遍历或递归移除目录。
    assert(startsWith(folder,tempdir) && isfolder(folder))
    for k = 1:numel(names)
        delete(fullfile(folder,names{k}))
    end
    rmdir(folder)
end

function write_utf8_log(filename,body)
    [file,msg] = fopen(filename,'w','n','UTF-8');
    assert(file~=-1,'%s',msg)
    cleanup = onCleanup(@() fclose(file)); %#ok<NASGU>
    fprintf(file,'%s',body);
    assert(isempty(ferror(file)),'日志写入失败')
end

function checkDesktopFiles(root)
    % 1.3 复算单文件命令。真实基础工作区操作另见复验手册。
    home = pwd;
    back = onCleanup(@() cd(home)); %#ok<NASGU>
    here = fullfile(root,'01_desktop','examples');
    cd(here)
    assert(strcmpi(which('read_pairs'),fullfile(here,'read_pairs.m')))
    n = 5;
    read_pairs
    assert(n == 5 && y == 10)
    n = 7;
    assert(y == 10)
    read_pairs
    assert(n == 7 && y == 14)

    hits = dir('**/count_slots.m');
    hits = hits(~[hits.isdir]);
    scripts = fullfile({hits.folder},{hits.name});
    three = fullfile(here,'three','count_slots.m');
    two = fullfile(here,'two','count_slots.m');
    assert(numel(hits) == 2 && all(ismember({three,two},scripts)))
    assert(isempty(which('count_slots')))
    run(three)
    assert(n == 4 && y == 12 && strcmpi(pwd,here))
    assert(isempty(which('count_slots')))
    run(two)
    assert(n == 4 && y == 8 && strcmpi(pwd,here))
    assert(isempty(which('count_slots')))
end

function checkProjects78(root)
    % 7.8 只检查多文件程序。创建、导入和引用工程各用隔离会话。
    home = pwd;
    back = onCleanup(@() cd(home)); %#ok<NASGU>
    chapter = fullfile(root,'07_functions');
    cd(fullfile(chapter,'examples'))
    old = path;
    restore = onCleanup(@() path(old)); %#ok<NASGU>
    [blocks,~,logText] = check_projects78();
    expected = fileread(fullfile(chapter,'assets','projects78.txt'),'Encoding','UTF-8');
    assert(numel(blocks) == 6 && strcmp(logText,strrep(expected,sprintf('\r\n'),newline)))
    assert(strcmp(old,path))
    assert(count_records13(4) == 8 && strcmp(old,path))
    assert(isempty(which('slot_total')))
end
