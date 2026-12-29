function check_chapter2_extra(folder)
% 核对第 2 章附加题的数值清单、函数图和两份日志。可选一个新的导出目录。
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
    [blocks,~,logText] = check_extra2();
    matchLog(assets,'extra2',logText)
    assert(numel(blocks)==15)
    independentChecks(blocks)
    check_data_lab(@check_extra2,@extra2_lab,'extra2',numericDir)
    matchLog(assets,'graph2ex',check_graph2ex(graphDir))
    disp('CHAPTER2_EXTRA_OK')
end

function matchLog(assets,name,actual)
    saved = fileread(fullfile(assets,[name '.txt']),'Encoding','UTF-8');
    assert(~contains(actual,'<a href=') && strcmp(strrep(saved,sprintf('\r\n'),newline),actual), ...
        '%s 回显与随书日志不一致。',name)
end

function independentChecks(blocks)
    for i = 1:numel(blocks)
        verifyOne(blocks(i).code,i)
    end
end

function verifyOne(sourceR,numberR)
    % 先声明将按下标读取的数组名，避免被解析成同名函数。
    a = []; b = []; v = []; q = []; m = []; x = []; k = []; e = []; j = [];
    evalc(sourceR);
    switch numberR
        case 1
            assert(max(abs(u.^3-8-c*x))<1e-13 && max(abs(q-v))<1e-12)
        case 2
            assert(all(a==8) && all(q==0) && isequal(v,[-1 0 1]))
        case 3
            assert(isnan(q(2)) && v(2)==1/3 && max(abs(q([1 3])-v([1 3])))<1e-12)
        case 4
            assert(max(abs(q.*(u+3)+12))<1e-10 && wrong(2)<-160 && wrong(3)>160)
        case 5
            assert(isequal(in,[false true true false]) && all(v(in)==-4) && all(v(~in)~=-4))
        case 6
            assert(isequal(a,[6.25 62.5 0 0]) && all(abs(b-3)<abs(x)))
        case 7
            assert(isequal(find(a~=b),[2 5]) && z(2) && z(3))
        case 8
            assert(isequal(find(isnan(v)),[3 4]) && all(abs(v(ok).*m(ok)-x(ok))<1e-14))
        case 9
            assert(max(abs(4*p-s.^2+d.^2))<1e-13)
        case 10
            assert(max(abs(r-s/4))<1e-12 && all(x>2/3) && all(y>0))
            assert(max(abs(y.^2-3*x.^2-4*x+4))<1e-12)
        case 11
            assert(isequal(sign(d),[1 1 -1]) && max(abs(d-4*cosd(t(1:3)-15)))<1e-12)
        case 12
            assert(isequal(k(j),[127 128]) && isequal(e(j),[-30 30]) && ~any(e==0))
        case 13
            assert(max(abs(q-18-11*h-2*h.^2))<1e-12 && max(abs(q-v))<1e-12)
        case 14
            assert(max(abs(q-5+6*h-2*h.^2))<1e-12 && max(abs(q-v))<1e-12)
        case 15
            assert(all(abs(q)<=b) && all(b==3*abs(h)))
        otherwise
            error('新清单需要补充独立检查。')
    end
end
