function check_limits208(folder,includeSymbolic)
% 核对 2.8 的数值清单、函数图和两份日志。可选一个新的导出目录。
% SPDX-License-Identifier: Apache-2.0
    arguments
        folder (1,:) char = ''
        includeSymbolic (1,1) logical = false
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
    [blocks,~,logText] = check_derivative208();
    matchLog(assets,'derivative208',logText)
    assert(numel(blocks)==29)
    for k = 1:numel(blocks)
        checkNumber(blocks(k).code,k)
    end
    check_data_lab(@check_derivative208,@derivative208_lab,'derivative208',numericDir)
    matchLog(assets,'graph208',check_graph208(graphDir))
    if includeSymbolic
        symbolicDir = '';
        if ~isempty(folder)
            symbolicDir = fullfile(folder,'symbols');
        end
        [symBlocks,~,symLog] = check_symbol208();
        matchLog(assets,'symbol208',symLog)
        checkSymbols(symBlocks(1).code)
        check_data_lab(@check_symbol208,@symbol208_lab,'symbol208',symbolicDir)
    end
    disp('LIMITS208_OK')
end

function matchLog(assets,name,actual)
    saved = fileread(fullfile(assets,[name '.txt']),'Encoding','UTF-8');
    assert(~contains(actual,'<a href=') && strcmp(strrep(saved,sprintf('\r\n'),newline),actual), ...
        '%s 回显与随书日志不一致。',name)
end

function checkNumber(source208,section208)
    % 预先声明供下标 end 使用的名字，避免被解析成同名函数。
    x = []; y = []; j = []; t = []; a = []; b = []; s = []; ta = [];
    evalc(source208);
    switch section208
        case 1  % 一行基点的高度与斜率
            assert(isequal(m,[2 5 5 14]) && isequal(y,[0 3 -3 12]))
        case 2  % 一列步长和一行基点
            assert(isequal(size(q),[4 3]) && max(abs(q-(3*x.^2+2+3*x.*h+h.^2)),[], "all")<1e-12)
        case 3  % 两行等长时只算了三对
            assert(isequal(p,diag(q).') && isequal(size(q),[3 3]))
        case 4  % 步长非零，动点却停在原处
            assert(isequal(u==x,[false true]) && q(2)==0)
        case 5  % 相邻差分属于哪个区间
            assert(isequal(dx,[1 2 1]) && isequal(m,[4 -2 4]))
        case 6  % 根式在端点能取值吗
            assert(isequaln(y,[NaN 0 1 2]) && isequaln(m,[NaN NaN .5 .25]))
        case 7  % 分式要检查两个分母
            assert(isequaln(q,[NaN NaN -1.5 -.5]))
        case 8  % 导数值和转置后的高度
            assert(isequal(m,[-3 9]) && isequal(y,[2 4]))
        case 9  % 左边、右边和跨过基点的斜率
            assert(max(abs([L+1 R-1 C]))<1e-12)
        case 10  % 有限步长下互不相等的差商
            assert(all(L<R) && max(abs([L+d R-d]))<1e-12)
        case 11  % 竖直方向附近的两种符号
            assert(all(u./h>0) && max(abs(v./h-1./u))<1e-12)
        case 12  % 同一批时刻的四阶导数
            assert(isequal(v,[-3 -2.25 0 3.75]) && all(j==6) && isequal(size(b),size(t)))
        case 13  % 用等间隔位置估计加速度
            assert(numel(a)==3 && max(abs(a-6*u))<1e-12)
        case 14  % 只改一个位置读数
            assert(max(abs(e-[.1 -.2 .1]))<1e-12)
        case 15  % 改变估计斜率的跨度
            assert(isequal(size(s),[2 5]) && max(abs(s(2,:)-[4.5 0 -1.5 0 4.5]-1/128))<1e-12)
        case 16  % 折线每一段的斜率
            assert(isequal(m,[2 0 -2 0 3]) && dy(3)==-4)
        case 17  % 在候选时刻估计生长速度
            assert(v(3)==max(v) && abs(v(3)-19.485)<1e-4 && abs(v(5)-15)<1e-6)
        case 18  % 同样两分钟内的读数变化
            assert(all(abs(r(1:2)-2*r(2:3))<1e-12) && abs(r(1)-3.924)<0.001)
        case 19  % 正弦曲线的跨点斜率
            assert(max(abs(d-q))<2e-6 && d(1)>1.99 && d(5)<-1.99)
        case 20  % 指数衰减与斜率的比值
            assert(all(d<0) && all(diff(d)>0) && max(abs(r+1))<2e-7)
        case 21  % 对数曲线按比例选取步长
            assert(all(a-h>0) && all(diff(d)<0) && max(abs(r-1))<0.000034)
        case 22  % 把一个斜率写到三个位置
            assert(isequal(u(x),[-5 1 10]) && isequal(du(x),[3 3 3]))
        case 23  % 对照三个切点
            assert(isequal(f(x),[11 11.5 11]) && isequal(df(x),[2 0 -2]))
        case 24  % 检查差商的两个输入
            assert(isequal(x(a),[-4 0 2 4]) && isequal(x(b),[0 4]))
        case 25  % 分别写回函数值和导数值
            assert(isequaln(v,[NaN 2/3 1/2 2/5]) && isequaln(d,[NaN NaN -1/16 -1/50]))
        case 26  % 从五个位置估计加加速度
            assert(isequal(ta,[2 3 4]) && isequal(a,[-3 0 3]) && isequal(j,3))
        case 27  % 同一点两侧的实立方根差商
            assert(isreal(u) && isequal(q,[2 8 32 32 8 2]))
        case 28  % 同一左段接两种右段
            assert(isequal(q1(1:3),[0 0 0]) && max(abs(q2-3*r))<1e-12)
        case 29  % 把斜率换成直线倾角
            assert(abs(theta(1)-116.565051177078)<1e-10 && theta(2)==0 && abs(sum(theta)-180)<1e-10)
    end
end

function checkSymbols(source208)
    evalc(source208);
    assert(isequal(double(v),[-3 9]) && isequal(expand(M),3*z^2-3))
end
