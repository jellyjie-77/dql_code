function r2 = R_square(y_true,y_predict)
y=[];
y_pred=[];
for i=1:length(y_true)
    if y_true(i)>0
        y=[y;y_true(i)];
        y_pred=[y_pred;y_predict(i)];%只统计真实功率不为零的时刻
    end
end
num=length(y_pred);
sum1=0;
sum2=0;
for i=1:num
    tmp=(y(i)-y_pred(i))^2;
    avg=(y(i)-mean(y))^2;
    sum1=sum1+tmp;
    sum2=sum2+avg;
end
r2=1-sum1/sum2;
