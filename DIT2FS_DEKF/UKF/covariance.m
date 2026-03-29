function c=covariance(a)
for  i = 1 :size(a, 2 ) 
     for  j = 1 :size(a, 2 ) 
        c(i,j) = sum((a(:,i) - mean(a(:,i))).* (a(:,j) - mean(a(:,j)))) / (size(a, 1 ) - 1 );
    end 
end
