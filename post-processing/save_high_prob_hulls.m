function save_high_prob_hulls(call,preds_clean,probs_clean, output_folder,im1,layer_1,layer_23,layer_4,layer_5,layer_6)
    tic
    prob_thresh=0.75;
    if ~exist(output_folder, 'dir')
       mkdir(output_folder)
    end
    [W,H, ~]=size(im1);
    clear im1;
    
    if ~isempty(layer_1)
        probs_1=zeros(size(probs_clean,1),1);
        for i=1:size(layer_1,2)
            probs_1=probs_1+probs_clean(:,layer_1(i));
        end
    end
    
    if ~isempty(layer_23)
        probs_23=zeros(size(probs_clean,1),1);
        for i=1:size(layer_23,2)
            probs_23=probs_23+probs_clean(:,layer_23(i));
        end
    end
    
    if ~isempty(layer_4)
        probs_4=zeros(size(probs_clean,1),1);
        for i=1:size(layer_4,2)
            probs_4=probs_4+probs_clean(:,layer_4(i));
        end
    end
    
    if ~isempty(layer_5)
        probs_5=zeros(size(probs_clean,1),1);
        for i=1:size(layer_5,2)
            probs_5=probs_5+probs_clean(:,layer_5(i));
        end
    end
    
    if ~isempty(layer_6)
        probs_6=zeros(size(probs_clean,1),1);
        for i=1:size(layer_6,2)
            probs_6=probs_6+probs_clean(:,layer_6(i));
        end
    end
    
    ids_1=[];
    ids_23=[];
    ids_4=[];
    ids_5=[];
    ids_6=[];
    
   for i=1:size(layer_1,2)
    ids_1=[ids_1;find(preds_clean==layer_1(i))];
   end
   for i=1:size(layer_23,2)
       ids_23=[ids_23;find(preds_clean==layer_23(i))];
   end
   for i=1:size(layer_4,2)
        ids_4=[ids_4;find(preds_clean==layer_4(i))];
   end
   for i=1:size(layer_5,2)
       ids_5=[ids_5;find(preds_clean==layer_5(i))];
   end
   for i=1:size(layer_6,2)
       ids_6=[ids_6;find(preds_clean==layer_6(i))];
   end
    
    if ~isempty(ids_1)
        call_1=call(:,ids_1(probs_1(ids_1)>prob_thresh));
        x=double(call_1(1,:));
        y=double(call_1(2,:));
        k = boundary(x',y',1.0);
%         im_1=zeros(W,H);
%         hold on;
%         plot(x(k),y(k),'w');
        bw=poly2mask(x(k),y(k),double(W),double(H));
        imwrite(bw,fullfile(output_folder,'hull_layer1_high.png'));
    end
    
    if ~isempty(ids_23)
        call_23=call(:,ids_23(probs_23(ids_23)>prob_thresh));
        x=double(call_23(1,:));
        y=double(call_23(2,:));
        k = boundary(x',y',1.0);
        bw=poly2mask(x(k),y(k),double(W),double(H));
        imwrite(bw,fullfile(output_folder,'hull_layer23_high.png'));
    end
    
    if ~isempty(ids_4)
        call_4=call(:,ids_4(probs_4(ids_4)>prob_thresh));
        x=double(call_4(1,:));
        y=double(call_4(2,:));
        k = boundary(x',y',1.0);
        bw=poly2mask(x(k),y(k),double(W),double(H));
        imwrite(bw,fullfile(output_folder,'hull_layer4_high.png'));
    end
    
    if ~isempty(ids_5)
        call_5=call(:,ids_5(probs_5(ids_5)>prob_thresh));
        x=double(call_5(1,:));
        y=double(call_5(2,:));
        k = boundary(x',y',1.0);
        bw=poly2mask(x(k),y(k),double(W),double(H));
        imwrite(bw,fullfile(output_folder,'hull_layer5_high.png'));
    end
    
    if ~isempty(ids_6)
        call_6=call(:,ids_6(probs_6(ids_6)>prob_thresh));
        x=double(call_6(1,:));
        y=double(call_6(2,:));
        k = boundary(x',y',1.0);
        bw=poly2mask(x(k),y(k),double(W),double(H));
        imwrite(bw,fullfile(output_folder,'hull_layer6_high.png'));
    end
    
    time_elapsed=toc;
    disp(strcat('HULL CREATION DONE in : ',num2str(time_elapsed),' seconds'));
end

