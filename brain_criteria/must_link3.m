function ML = must_link3(num_must_links,cortical_depth,centroids)
%given rectangle
rect_pos=[5000,3000,13000-5000,8000-3000];
%get all points in this, and link them based on cortical depth
ids_rect=find(centroids(1,:)>=rect_pos(1) & centroids(2,:)>=rect_pos(2) & centroids(1,:)<=rect_pos(1)+rect_pos(3) & centroids(2,:)<=rect_pos(2)+rect_pos(4));
centroids_rect=centroids(:,ids_rect);
cortical_rect=cortical_depth(ids_rect);

%thickness in this region
%layer 1: 123 +/- 4.9 um
%layer 2+3: 457 +/- 9.4 um
%layer 4: 152 +/- 7.0 um
%layer 5a: 209 +/- 10.2 um
%layer 5b: 321 +/- 8.8 um
%layer 6: 565 +/- 11.5 um
%total: 1827 um

min_d=min(cortical_depth);
max_d=max(cortical_depth);
range_d=range(cortical_depth);

layer_6_d1=min_d;
layer_6_d2=layer_6_d1 + range_d*(565-11.5)/1827;

layer_5_d1=min_d+range_d*(565+11.5)/1827;
layer_5_d2=min_d+range_d*(565+321+209-8.8)/1827;

layer_4_d1=min_d+range_d*(565+321+209+8.8)/1827;
layer_4_d2=min_d+range_d*(565+321+209+152-19.0)/1827;

layer_23_d1=min_d+range_d*(565+321+209+152+19.0)/1827;
layer_23_d2=min_d+range_d*(565+321+209+152+457-9.4)/1827;

layer_1_d1=min_d+range_d*(565+321+209+152+457+9.4)/1827;
layer_1_d2=min_d+range_d*(565+321+209+152+457+123-4.9)/1827;

ids1=find(cortical_rect>=max_d-layer_1_d2 & cortical_rect<=max_d-layer_1_d1);
ids23=find(cortical_rect>=max_d-layer_23_d2 & cortical_rect<=max_d-layer_23_d1);
ids4=find(cortical_rect>=max_d-layer_4_d2 & cortical_rect<=max_d-layer_4_d1);
ids5=find(cortical_rect>=max_d-layer_5_d2 & cortical_rect<=max_d-layer_5_d1);
ids6=find(cortical_rect>=max_d-layer_6_d2 & cortical_rect<=max_d-layer_6_d1);

ML{1,1}=ids_rect(ids1);
ML{2,1}=ids_rect(ids23);
ML{3,1}=ids_rect(ids4);
ML{4,1}=ids_rect(ids5);
ML{5,1}=ids_rect(ids6);
% 
% imshow(im1);
% hold on;
% plot(centroids_1(1,:),centroids_1(2,:),'ro');
% hold on;
% plot(centroids_23(1,:),centroids_23(2,:),'go');
% hold on;
% plot(centroids_4(1,:),centroids_4(2,:),'bo');
% hold on;
% plot(centroids_5(1,:),centroids_5(2,:),'yo');
% hold on;
% plot(centroids_6(1,:),centroids_6(2,:),'mo');

end

