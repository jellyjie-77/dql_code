%IT2DIRM-DFM
function [yu,yl]=IT2meb2(n,i,x,xmin,xmax)%q个模糊集上的隶属度函数
h=(xmax-xmin)/(n-1);
deltah=0.01*h;%uncertainty of fuzzy membership value <=0.5*h
if i==1
   if x < xmin %第一个模糊集上的隶属度描述
      yu=1;%upper membership function
      yl=1;%lower membership function
   end
   if x >= xmin && x < xmin+h
         yu=(xmin-x+h)/(h+0.0000000000000000000001);
   end
   if x >= xmin && x < xmin+h-deltah
         yl=(xmin-x+h-deltah)/(h-deltah+0.0000000000000000000001);
   end   
   if x >= xmin+h
      yu=0;
   end
   if x >= xmin+h-deltah
      yl=0;
   end
end
if i > 1 && i < n
   if x < xmin+(i-2)*h || x > xmin+i*h %"或"
      yu=0;
   end
   if x < xmin+(i-2)*h+deltah || x > xmin+i*h-deltah %||-"或"
      yl=0;
   end
   if x >= xmin+(i-2)*h && x < xmin+(i-1)*h
      yu=(x-xmin-(i-2)*h)/(h+0.0000000000000000000001);
   end
   if x >= xmin+(i-2)*h+deltah && x < xmin+(i-1)*h
      yl=(x-xmin-(i-2)*h-deltah)/(h-deltah+0.0000000000000000000001);
   end
   if x >= xmin+(i-1)*h && x <= xmin+i*h
      yu=(-x+xmin+i*h)/(h+0.0000000000000000000001);
   end
   if x >= xmin+(i-1)*h && x <= xmin+i*h-deltah
      yl=(-x+xmin+i*h-deltah)/(h-deltah+0.0000000000000000000001);
   end
end
if i==n %第n个模糊集上的隶属度描述
   if x < xmax-h
      yu=0;
   end
   if x <xmax-h+deltah
      yl=0;
   end
   if x >= xmax-h && x < xmax
         yu=(-xmax+x+h)/(h+0.0000000000000000000001);
   end
   if x >= xmax-h+deltah && x < xmax
         yl=(-xmax+x+h-deltah)/(h-deltah+0.0000000000000000000001);
   end   
   if x >= xmax
      yu=1;
      yl=1;
   end
end