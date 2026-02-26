function save_high_prob_hulls_new(call,preds_clean,probs_clean, output_folder,im1,thresh_vals)
    tic
    
    if ~exist(output_folder, 'dir')
       mkdir(output_folder)
    end
    [W,H, ~]=size(im1);
    clear im1;
    
   unique_layers=unique(preds_clean);
   names={'1','23','4','5','6'};
   
   for i=1:size(unique_layers,2)
       ids_i=find(preds_clean==unique_layers(i));
       call_i=call(:,ids_i(probs_clean(ids_i,unique_layers(i)+1)>thresh_vals(unique_layers(i))));
       x=double(call_i(1,:));
       y=double(call_i(2,:));
       k = boundary(x',y',1.0);
       bw=poly2mask(x(k),y(k),double(W),double(H));
       imwrite(bw,fullfile(output_folder,strcat('hull_layer_',string(names(unique_layers(i)+1)),'_high.png')));
   end
    
    time_elapsed=toc;
    disp(strcat('CONFIDENT HULL CREATION DONE in : ',num2str(time_elapsed),' seconds'));
end

