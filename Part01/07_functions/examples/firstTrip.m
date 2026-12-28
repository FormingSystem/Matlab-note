function hit = firstTrip(A)
    hit = [0 0];
    for k = 2:size(A,2)
        for r = 1:size(A,1)
            if A(r,k)>=3 && A(r,k-1)>=3
                hit = [k r];
                break
            end
        end
        if hit(1)>0, break, end
    end
end
