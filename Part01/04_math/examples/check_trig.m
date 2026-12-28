% 独立复算 4.3 的十三段程序，与连续运行的回显和最终工作区对照。
% SPDX-License-Identifier: Apache-2.0
check_book_trig

function check_book_trig
    source = fullfile(fileparts(mfilename('fullpath')),'trig_angles.m');
    script = fileread(source,'Encoding','UTF-8');
    [labels,parts] = regexp(script,'(?m)^%% [^\r\n]*\r?\n','match','split');
    assert(numel(labels)==13 && isempty(strtrim(parts{1})))
    combined = '';
    finalValues = struct();
    for k = 1:numel(labels)
        title = strtrim(labels{k}(4:end));
        assert(startsWith(title,sprintf('【%02d】',k)))
        [s,transcript] = run_section(parts{k+1});
        check_values(k,s,parts{k+1})
        fprintf('%s\n%s\n\n',title,strtrim(transcript))
        combined = [combined transcript]; %#ok<AGROW>
        % 重名变量以最后一次赋值为准，其余变量应保留原值。
        names = fieldnames(s);
        for j = 1:numel(names)
            finalValues.(names{j}) = s.(names{j});
        end
    end
    [actual,output] = run_section('',source);
    assert(isequaln(orderfields(actual),orderfields(finalValues)))
    assert(strcmp(regexprep(combined,'\s+',' '),regexprep(output,'\s+',' ')))
    check_exercises
    disp('TRIG_OK sections=13')
end

function [data,transcript] = run_section(block,source)
    format short
    format compact
    if nargin==2
        transcript = evalc('run(source)');
    else
        transcript = evalc(block);
    end
    % 一次性读出变量，避免使用循环下标覆盖【06】的 k。
    names = setdiff(who,{'block','source','transcript'});
    data = cell2struct(eval(['{' strjoin(names,',') '}']),names,2);
    assert(all(structfun(@(v) isa(v,'double') || islogical(v),data)))
end

function check_values(k,s,block)
    switch k
        case 1
            near(s.atZero,[0 0])
            near(s.byRad,-0.988031624092862)
            near(s.byDeg,0.5)
        case 2
            near([s.r s.manual],[pi/6 pi/6])
            near(s.back,30)
            near(s.same,0.5)
            near(s.twice,0.009138395397176)
        case 3
            near([s.x s.y],[5*sqrt(3) 5])
            near([s.slope s.byRatio],[1 1]/sqrt(3))
        case 4
            assert(s.horizontal==0 && s.byDeg==Inf)
            assert(isfinite(s.byRad) && s.byRad>1e15)
        case 5
            assert(s.residual~=0 && abs(s.residual)<eps)
            assert(s.degrees==0 && s.halfTurn==0 && s.quarterTurn==0)
        case 6
            near(s.inRad,[pi/6 2*pi/3 -pi/4])
            near(s.inDeg,[30 120 -45])
            assert(islogical(s.atEnd) && s.atEnd && s.edge==90)
        case 7
            near([s.s s.principal s.other s.again s.reciprocal],[0.5 30 150 0.5 2])
            near(sind(s.principal),s.s)
        case 8
            assert(~isreal(s.outside) && isnan(s.d))
            near(sind(s.outside),1.01)
            valid = run_section(strrep(block,'s = 1.01;', 's = -1;'));
            assert(valid.d==-90)
        case 9
            near(s.slopes,[-0.75 -0.75])
            near(s.one,-36.869897645844)
            near(s.both,[143.130102354156 -36.869897645844])
            near(s.check,s.both(1))
            near(s.r,2.498091544796509)
        case 10
            assert(isequal([s.east s.north s.west s.south s.below],[0 90 180 -90 -180]))
        case 11
            assert(s.raw==0 && isnan(s.d))
            east = run_section(strrep(block,'x = 0;', 'x = 1;'));
            north = run_section(strrep(block,'y = 0;', 'y = 1;'));
            assert(east.d==0 && north.d==90)
        case 12
            assert(s.dx==-4 && s.dy==3 && s.L==5)
            near(s.d,143.130102354156)
            near(s.back,[2 5])
            still = run_section(strrep(block,'x1 = 2; y1 = 5;', 'x1 = 6; y1 = 2;'));
            assert(still.L==0 && isnan(still.d))
            near(still.back,[6 2])
        case 13
            near(s.same,[45 45])
            near([s.right s.wrong],[143.130102354156 -53.130102354156])
            near(s.test,[3 -4])
            near(hypot(s.test(1),s.test(2)),s.L)
    end
end

function near(actual,expected)
    assert(isequal(size(actual),size(expected)))
    assert(all(abs(actual-expected)<1e-12,'all'))
end

function check_exercises
    disp('【R1】哪一个角度单位')
    a = 60;
    first = cosd(a)
    second = cos(a)
    fixed = cos(deg2rad(a))
    near([first second fixed],[0.5 -0.952412980415156 0.5])

    disp('【R2】余弦能否分辨上下')
    d = -60;
    c = cosd(d)
    pair = [acosd(c), -acosd(c)]
    signs = [sind(pair(1)), sind(pair(2))]
    near(pair,[60 -60])
    near(signs,[1 -1]*sqrt(3)/2)

    disp('【P1】由水平投影反求转角')
    L = 12; x = -6;
    result = arm_angle(L,x)
    near(result,[120 2*pi/3 -6])
    assert(isequaln(arm_angle(L,13),[NaN NaN NaN]))

    disp('【P2】看清返回的方向')
    dx = -3; dy = -4;
    [L,d,back] = displacement(dx,dy);
    L
    d
    back
    near(L,5)
    near(d,-126.869897645844)
    near(back,[-3 -4])
    [L,d,back] = displacement(0,0);
    assert(L==0 && isnan(d) && isequal(back,[0 0]))
end

% 同一段题解分别代入题面数据和边界数据。
function result = arm_angle(L,x)
    c = x/L;
    if abs(c) <= 1
        d = acosd(c);
        r = deg2rad(d);
        back = L*cos(r);
    else
        d = NaN; r = NaN; back = NaN;
    end
    result = [d,r,back];
end

function [L,d,back] = displacement(dx,dy)
    L = hypot(dx,dy);
    if dx == 0 && dy == 0
        d = NaN; back = [0 0];
    else
        d = atan2d(dy,dx);
        back = [L*cosd(d), L*sind(d)];
    end
end
