function [ML,CL,num_const] = get_manual_labels(cs,preds,im1)
%  im=imread('S1_R2C4_8bit_6.png');
%  im1(:,:,1)=imadjust(im);
%  im1(:,:,2)=imadjust(im);
%  im1(:,:,3)=imadjust(im);
 
 width=1500;
 height=1000;
 
set(gcf,'position',[1,1,width,height])
imshow(im1);
hold on;
scatter(cs(1,:),cs(2,:),1,preds);
colormap(jet);
colorbar;
i=1;
keep_ml='Y';
while keep_ml=='Y' || keep_ml=='y'
    disp('Connect two must-link pairs');
    hold on;
    p=drawline('SelectedColor','green');
    p1=p.Position(1,:);
    p2=p.Position(2,:);
    dist1 = sum((double(cs)-p1').^2,1);
    dist2 = sum((double(cs)-p2').^2,1);
    %find the smallest distance and use that as an index into B:
    id1=find(dist1 == min(dist1));
    id2=find(dist2 == min(dist2));
    ML{i}=[id1,id2];
    i=i+1;
    keep_ml=input('Keep labeling must-links? Y/N','s');
 end
ml_cnt=i-1;
clf;
pause(5/1000);

clf;
set(gcf,'position',[1,1,width,height])
imshow(im1);
hold on;
scatter(cs(1,:),cs(2,:),1,preds);
colormap(jet);
colorbar;
i=1;
keep_cl='Y';
while keep_cl=='Y' || keep_cl=='y'
    hold on;
    disp('Connect two cannot-link pairs');
    p=drawline('SelectedColor','red');
    p1=p.Position(1,:);
    p2=p.Position(2,:);
    dist1 = sum((double(cs)-p1').^2,1);
    dist2 = sum((double(cs)-p2').^2,1);
    %find the smallest distance and use that as an index into B:
    id1=find(dist1 == min(dist1));
    id2=find(dist2 == min(dist2));
    CL{i}=[id1,id2];
    i=i+1;
    keep_cl=input('Keep labeling cannot-links? Y/N','s');
end
  cl_cnt=i-1;
  num_const=ml_cnt+cl_cnt;
  clf;
end


