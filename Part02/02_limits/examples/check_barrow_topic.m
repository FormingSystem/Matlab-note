function check_barrow_topic(folder)
% 核对 写作专题的数值清单、函数图和两份日志。可选一个新的导出目录。
% SPDX-License-Identifier: Apache-2.0
    arguments
        folder (1,:) char = ''
    end
    numericDir = '';
    graphDir = '';
    if ~isempty(folder)
        assert(~isfile(folder) && ~isfolder(folder),'请指定尚未使用的导出目录。')
        [ok,message,id] = mkdir(folder);
        assert(ok && isempty(id),'无法新建导出目录。%s',message)
        numericDir = fullfile(folder,'numbers');
        graphDir = fullfile(folder,'graphs');
    end
    restore = limits902_path(); %#ok<NASGU>
    assets = fullfile(fileparts(fileparts(mfilename('fullpath'))),'assets');
    [blocks,~,logText] = check_barrow();
    matchLog(assets,'barrow',logText)
    assert(numel(blocks)==8)
    for k = 1:numel(blocks)
        checkNumber(blocks(k).code,k)
    end
    check_data_lab(@check_barrow,@barrow_lab,'barrow',numericDir)
    matchLog(assets,'barrow_graph',check_barrow_graph(graphDir))
    disp('BARROW_TOPIC_OK')
end

function matchLog(assets,name,actual)
    saved = fileread(fullfile(assets,[name '.txt']),'Encoding','UTF-8');
    assert(~contains(actual,'<a href=') && strcmp(strrep(saved,sprintf('\r\n'),newline),actual), ...
        '%s 回显与随书日志不一致。',name)
end

function checkNumber(sourceText,sectionNumber)
    evalc(sourceText);
    switch sectionNumber
        case 1  % 从两侧靠近同一点
            assert(isequal(x-1,h) && isnan(q(3)) && s(3)==5 && isequal(q(k),s(k)))
        case 2  % 由线段长度还原切线
            assert(xT==2/5 && t==3/5 && L(1)==3 && L(xT)==0 && L(2)-L(1)==5)
        case 3  % 同一横坐标上的两个点
            assert(a==69/64 && b==5/4 && f(x)-L(x)==11/64)
        case 4  % 两条过点直线的误差
            assert(all(abs(r4-r5-1)<1e-12) && all(abs(r5-(3*d+d.^2))<1e-12))
        case 5  % 双向位移的电压误差
            assert(isequal(ok,logical([1 1 0 0])) && left(3)<4.8 && right(3)>4.8)
            for offset = [-d d]
                assert(abs(E(offset)-1000*((1+offset)^3+2*(1+offset)-3-5*offset))<1e-11)
            end
        case 6  % 换一条曲线求两种长度
            assert(isequal(q,4+h) && xT==0.75 && L(xT)==0 && L(2)==f(2))
        case 7  % 用更近的点检查割线
            assert(k==3.75 && isequal(s-k,r) && r(1)==0 && r(3)>r(2))
        case 8  % 改用水平基线再换回原坐标
            assert(L(xT)==base && L(0)==f(0) && L(1)-L(0)==2 && Y(xT)==0)
    end
end
