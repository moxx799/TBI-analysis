function [centroids_mask,features_mask] = region_of_operation(centroids, features, region_id, mask_dir)
if region_id==0
    centroids_mask=centroids';
    features_mask=features';
else
    if region_id==1
        %TOP MASK
        mask=imread(fullfile(mask_dir,'cortex_top_ver2.tif'));
    else
        %BOTTOM MASK
        mask=imread(fullfile(mask_dir,'cortex_bottom_ver2.tif'));
    end
    ids_mask=[];
    for i=1:size(centroids,1)
        if mask(centroids(i,2),centroids(i,1))>0
            ids_mask=[ids_mask;i];
        end
    end
    centroids_mask=centroids(ids_mask,:)';
    features_mask=features(ids_mask,:)';
end
end

