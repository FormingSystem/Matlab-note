%% 【01】按量程名选择满量程电压
band = "low";
switch band
    case "low"
        scaleV = 2;
    case "high"
        scaleV = 10;
    otherwise
        scaleV = NaN;
end
scaleV

%% 【02】两个候选值都等于 2
hits = 0;
switch 2
    case 1+1
        hits = hits + 1;
    case 2
        hits = hits + 10;
end
hits

%% 【03】后一个候选是否求值
a = 8;
key = 2;
switch key
    case 2
        out = 20;
    case a(2)
        out = 80;
end
out

%% 【04】相邻的两个分支
key = 1;
out = 0;
switch key
    case 1
    case 2
        out = 7;
    otherwise
        out = -1;
end
out

%% 【05】两个值共用一组语句
key = 1;
out = 0;
switch key
    case {1,2}
        out = 7;
    otherwise
        out = -1;
end
out

%% 【06】拼写不匹配
band = "HIGH";
switch band
    case "low"
        scaleV = 2;
    case "high"
        scaleV = 10;
    otherwise
        scaleV = NaN;
end
scaleV

%% 【07】省去默认分支后读到旧值
scaleV = 2;
band = "HIGH";
switch band
    case "low"
        scaleV = 2;
    case "high"
        scaleV = 10;
end
after = 1
scaleV

%% 【08】改用数值模式码
modeID = 9;
switch modeID
    case 1
        scaleV = 2;
    case 2
        scaleV = 10;
    otherwise
        scaleV = NaN;
end
scaleV

%% 【09】把比较结果当成候选值
raw = 250;
switch raw
    case raw >= 0 && raw <= 1000
        valid = 1;
    otherwise
        valid = 0;
end
valid

%% 【10】直接判断读数所在的范围
raw = 250;
if raw >= 0 && raw <= 1000
    valid = 1;
else
    valid = 0;
end
valid

%% 【11】只在读取命令下检查读数
cmd = "read";
raw = 1001;
switch cmd
    case "read"
        if raw >= 0 && raw <= 1000
            status = 1;
        else
            status = -1;
        end
    case "reset"
        status = 0;
    otherwise
        status = -2;
end
status

%% 【12】切换量程并换算电压
band = "high";
raw = 250;
switch band
    case "low"
        scaleV = 2;
    case "high"
        scaleV = 10;
    otherwise
        scaleV = NaN;
end
if raw >= 0 && raw <= 1000
    voltageV = raw * scaleV / 1000;
else
    voltageV = NaN;
end
voltageV
