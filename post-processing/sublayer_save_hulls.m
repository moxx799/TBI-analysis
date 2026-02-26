function sublayer_save_hulls(call,preds_clean, output_folder,im1,layer_1,layer_23,layer_4,layer_5,layer_6)
    tic
    if ~exist(output_folder, 'dir')
       mkdir(output_folder)
    end
    [W,H, ~]=size(im1);
    clear im1;
    
   for i=1:size(layer_1,2)
    ids_1=preds_clean==layer_1(i);
    call_1=call(:,ids_1);
    x=double(call_1(1,:));
    y=double(call_1(2,:));
    k = boundary(x',y',1.0);
    bw=poly2mask(x(k),y(k),double(W),double(H));
    imwrite(bw,fullfile(output_folder,strcat('hull_cluster_',num2str(layer_1(i)),'.png')));
   end
   for i=1:size(layer_23,2)
       ids_23=preds_clean==layer_23(i);
       call_23=call(:,ids_23);
       x=double(call_23(1,:));
       y=double(call_23(2,:));
       k = boundary(x',y',1.0);
       bw=poly2mask(x(k),y(k),double(W),double(H));
       imwrite(bw,fullfile(output_folder,strcat('hull_cluster_',num2str(layer_23(i)),'.png')));
   end
   for i=1:size(layer_4,2)
       ids_4=preds_clean==layer_4(i);
       call_4=call(:,ids_4);
       x=double(call_4(1,:));
       y=double(call_4(2,:));
       k = boundary(x',y',1.0);
       bw=poly2mask(x(k),y(k),double(W),double(H));
       imwrite(bw,fullfile(output_folder,strcat('hull_cluster_',num2str(layer_4(i)),'.png')));
   end
   for i=1:size(layer_5,2)
       ids_5=preds_clean==layer_5(i);
       call_5=call(:,ids_5);
       x=double(call_5(1,:));
       y=double(call_5(2,:));
       k = boundary(x',y',1.0);
       bw=poly2mask(x(k),y(k),double(W),double(H));
       imwrite(bw,fullfile(output_folder,strcat('hull_cluster_',num2str(layer_5(i)),'.png')));
   end
   for i=1:size(layer_6,2)
       ids_6=preds_clean==layer_6(i);
       call_6=call(:,ids_6);
       x=double(call_6(1,:));
       y=double(call_6(2,:));
       k = boundary(x',y',1.0);
       bw=poly2mask(x(k),y(k),double(W),double(H));
       imwrite(bw,fullfile(output_folder,strcat('hull_cluster_',num2str(layer_6(i)),'.png')));
   end
    
    time_elapsed=toc;
    disp(strcat('SUBLAYER HULL CREATION DONE in : ',num2str(time_elapsed),' seconds'));
end

