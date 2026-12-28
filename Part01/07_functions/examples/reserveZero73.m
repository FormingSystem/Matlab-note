function guard = reserveZero73()
    names = who('global');
    if ismember('bookZero73',names)
        error('Book:Busy','名称已占用')
    end
    guard = onCleanup(@release73);
end
function release73()
    clear global bookZero73
end
