function  [thresh_vals]=uncertainty_maps_new(im1,call, probs_clean,preds_clean,output_folder, mode)
   tic
   if ~exist(output_folder, 'dir')
       mkdir(output_folder)
    end
    if nargin<6
       mode='layer';
   end
   %mode: layer (operates on a layer) or full (operates on whole cortex)
   RdYlGn=cbrewer('div', 'RdYlGn', 10);
   colors = colormap(RdYlGn);

      %% uncertainty maps draw for each layer
   unique_layers=unique(preds_clean);
   names={'1','23','4','5','6'};
   thresh_vals=zeros(5,1);
   for i=1:size(unique_layers,2)
        thresh_vals(unique_layers(i)+1)=0.75*graythresh(probs_clean(preds_clean==unique_layers(i),unique_layers(i)+1));
        clf;
        imshow(im1);
        hold on;
        scatter(call(1,preds_clean==unique_layers(i)),call(2,preds_clean==unique_layers(i)),2,probs_clean(preds_clean==unique_layers(i),unique_layers(i)+1));
        colormap(RdYlGn);
        h=colorbar;set(h,'ylim',[0.0,1.0]);
        caxis([0.0,1.0]);
        saveas(gcf,fullfile(output_folder,strcat('layer_',string(names(unique_layers(i)+1)),'_uncertainty_map_',mode,'.png')));
   end

   
   time_elapsed=toc;
   disp(strcat('UNCERTAINTY MAPS CREATED in : ',num2str(time_elapsed),' seconds'));
end

