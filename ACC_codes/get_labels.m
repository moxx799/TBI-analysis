function [ML_new,CL_new,cnt_all] = get_labels(cs,pairs_X,pairs_Y,im1,output_folder,type,iter)
clf;
%im=imread('S1_R2C4_8bit_6.png');

ML_new={};
CL_new={};
cnt_ML=0;
cnt_CL=0;

for i=1:length(pairs_X)
    label=show_to_label(im1, cs(1,pairs_X(i,1)), cs(2,pairs_X(i,1)), cs(1,pairs_X(i,2)), cs(2,pairs_X(i,2)));
    if label==1
        cnt_ML=cnt_ML+1;
        ML_new{cnt_ML}=pairs_X(i,:);
    else
        if label==0
            cnt_CL=cnt_CL+1;
            CL_new{cnt_CL}=pairs_X(i,:);
        end
    end
    clf;
    
end

for i=1:length(pairs_Y)
    label=show_to_label(im1, cs(1,pairs_Y(i,1)), cs(2,pairs_Y(i,1)), cs(1,pairs_Y(i,2)), cs(2,pairs_Y(i,2)));
    if label==1
        cnt_ML=cnt_ML+1;
        ML_new{cnt_ML}=pairs_Y(i,:);
    else
        if label==0
            cnt_CL=cnt_CL+1;
            CL_new{cnt_CL}=pairs_Y(i,:);
        end
    end
    clf;
end

%%show all labels
imshow(im1);
hold on;
for i=1:numel(ML_new)
    j=ML_new{i};
    x1=cs(1,j(1));
    x2=cs(1,j(2));
    y1=cs(2,j(1));
    y2=cs(2,j(2));
    plot([x1, x2], [y1, y2],'g*-');
    hold on;
end
for i=1:numel(CL_new)
    j=CL_new{i};
    x1=cs(1,j(1));
    x2=cs(1,j(2));
    y1=cs(2,j(1));
    y2=cs(2,j(2));
    plot([x1, x2], [y1, y2],'r*-');
    hold on;
end
%plot([x1, x2], [y1, y2],'r*-')
saveas(gcf,fullfile(output_folder,'iterations',strcat(type,'_labels_iter_',num2str(iter),'.png')));
cnt_all=cnt_ML+cnt_CL;
end
