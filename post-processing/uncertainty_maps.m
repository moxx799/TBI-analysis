function  uncertainty_maps(im1,call, probs_clean,preds_clean,layer_1,layer_23,layer_4,layer_5,layer_6,output_folder, mode)
   tic
   if ~exist(output_folder, 'dir')
       mkdir(output_folder)
    end
    if nargin<9
       mode='layer';
   end
   %mode: layer (operates on a layer) or full (operates on whole cortex)
   RdYlGn=cbrewer('div', 'RdYlGn', 10);
   colors = colormap(RdYlGn);
   if strcmp(mode,'full')
    %% uncertainty maps draw for whole

    if ~isempty(layer_1)
        probs_1=zeros(size(probs_clean,1),1);
        for i=1:size(layer_1,2)
            probs_1=probs_1+probs_clean(:,layer_1(i));
        end
        clf;
        imshow(im1);
        hold on;
        scatter(call(1,:),call(2,:),2,probs_1);
        colormap(RdYlGn);
        caxis([0.0,1.0])
        h=colorbar;set(h,'ylim',[0.0,1.0]);
        saveas(gcf,fullfile(output_folder,strcat('layer_1_',mode,'_uncertainty_map.png')));
    end

    if ~isempty(layer_23)
        probs_23=zeros(size(probs_clean,1),1);
        for i=1:size(layer_23,2)
            probs_23=probs_23+probs_clean(:,layer_23(i));
        end
        clf;
        imshow(im1);
        hold on;
        scatter(call(1,:),call(2,:),2,probs_23);
        colormap(RdYlGn);
        h=colorbar;set(h,'ylim',[0.0,1.0]);
        saveas(gcf,fullfile(output_folder,strcat('layer_23_',mode,'_uncertainty_map.png')));
    end

    if ~isempty(layer_4)
        probs_4=zeros(size(probs_clean,1),1);
        for i=1:size(layer_4,2)
            probs_4=probs_4+probs_clean(:,layer_4(i));
        end
        clf;
        imshow(im1);
        hold on;
        scatter(call(1,:),call(2,:),2,probs_4);
        colormap(RdYlGn);
        h=colorbar;set(h,'ylim',[0.0,1.0]);
        saveas(gcf,fullfile(output_folder,strcat('layer_4_',mode,'_uncertainty_map.png')));
    end

    if ~isempty(layer_5)
        probs_5=zeros(size(probs_clean,1),1);
        for i=1:size(layer_5,2)
            probs_5=probs_5+probs_clean(:,layer_5(i));
        end
        clf;
        imshow(im1);
        hold on;
        scatter(call(1,:),call(2,:),2,probs_5);
        colormap(RdYlGn);
        h=colorbar;set(h,'ylim',[0.0,1.0]);
        saveas(gcf,fullfile(output_folder,strcat('layer_5_',mode,'_uncertainty_map.png')));
    end

    if ~isempty(layer_6)
        probs_6=zeros(size(probs_clean,1),1);
        for i=1:size(layer_6,2)
            probs_6=probs_6+probs_clean(:,layer_6(i));
        end
        clf;
        imshow(im1);
        hold on;
        scatter(call(1,:),call(2,:),2,probs_6);
        colormap(RdYlGn);
        h=colorbar;set(h,'ylim',[0.0,1.0]);
        saveas(gcf,fullfile(output_folder,strcat('layer_6_',mode,'_uncertainty_map.png')));
    end
   else
      %% uncertainty maps draw for each layer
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
    
    probs=zeros(size(probs_clean,1),5);
   
    for i=1:size(layer_1,2)
       probs(:,1)=probs(:,1)+probs_clean(:,layer_1(i));
    end
    for i=1:size(layer_23,2)
       probs(:,2)=probs(:,2)+probs_clean(:,layer_23(i));
    end
     for i=1:size(layer_4,2)
       probs(:,3)=probs(:,3)+probs_clean(:,layer_4(i));
    end
    for i=1:size(layer_5,2)
       probs(:,4)=probs(:,4)+probs_clean(:,layer_5(i));
    end
    for i=1:size(layer_6,2)
       probs(:,5)=probs(:,5)+probs_clean(:,layer_6(i));
    end
    
    %normalize 
    probs=probs./sum(probs,2);
    
    if ~isempty(layer_1)
        clf;
        imshow(im1);
        hold on;
        scatter(call(1,ids_1),call(2,ids_1),2,probs(ids_1,1));
        colormap(RdYlGn);
        h=colorbar;set(h,'ylim',[0.0,1.0]);
        caxis([0.0,1.0]);
        saveas(gcf,fullfile(output_folder,strcat('layer_1_',mode,'_uncertainty_map.png')));
    end

    if ~isempty(layer_23)
        clf;
        imshow(im1);
        hold on;
        scatter(call(1,ids_23),call(2,ids_23),2,probs(ids_23,2));
        colormap(RdYlGn);
        h=colorbar;set(h,'ylim',[0.0,1.0]);
        caxis([0.0,1.0]);
        saveas(gcf,fullfile(output_folder,strcat('layer_23_',mode,'_uncertainty_map.png')));
    end

    if ~isempty(layer_4)
        clf;
        imshow(im1);
        hold on;
        scatter(call(1,ids_4),call(2,ids_4),2,probs(ids_4,3));
        colormap(RdYlGn);
        h=colorbar;set(h,'ylim',[0.0,1.0]);
        caxis([0.0,1.0]);
        saveas(gcf,fullfile(output_folder,strcat('layer_4_',mode,'_uncertainty_map.png')));
    end

    if ~isempty(layer_5)
        clf;
        imshow(im1);    
        hold on;
        scatter(call(1,ids_5),call(2,ids_5),2,probs(ids_5,4));   
        colormap(RdYlGn);
        h=colorbar;set(h,'ylim',[0.0,1.0]);
        caxis([0.0,1.0]);
        saveas(gcf,fullfile(output_folder,strcat('layer_5_',mode,'_uncertainty_map.png')));
    end

    if ~isempty(layer_6)
        clf;
        imshow(im1);
        hold on;
        scatter(call(1,ids_6),call(2,ids_6),2,probs(ids_6,5));
        colormap(RdYlGn);
        h=colorbar;set(h,'ylim',[0.0,1.0]);
        caxis([0.0,1.0]);
        saveas(gcf,fullfile(output_folder,strcat('layer_6_',mode,'_uncertainty_map.png')));
    end
    
    %% plotting all maps together
    %This is buggy
%     imshow(im1);
%     hold on;
%     if ~isempty(layer_1)
%     scatter(call(1,ids_1),call(2,ids_1),2,probs_1);
%     hold on;
%     end
%     if ~isempty(layer_23)
%     scatter(call(1,ids_23),call(2,ids_23),2,probs_23);
%     hold on;
%     end
%     if ~isempty(layer_4)
%     scatter(call(1,ids_4),call(2,ids_4),2,probs_4);
%     hold on;
%     end
%     if ~isempty(layer_5)
%     scatter(call(1,ids_5),call(2,ids_5),2,probs_5);
%     hold on;
%     end
%     if ~isempty(layer_6)
%     scatter(call(1,ids_6),call(2,ids_6),2,probs_6);
%     end
%     colormap(RdYlGn);
%     saveas(gcf,fullfile(output_folder,strcat('all_',mode,'_uncertainty_map.png')));
%  
   end
   time_elapsed=toc;
   disp(strcat('UNCERTAINTY MAPS CREATED in : ',num2str(time_elapsed),' seconds'));
end

