function row = globalTrial73(drop)
    guard = reserveZero73();
    global bookZero73
    blank = isempty(bookZero73);
    bookZero73 = 5;
    if drop
        clear global bookZero73
    else
        clear bookZero73
    end
    left = exist('bookZero73','var');
    row = [blank left peekZero73()];
end
