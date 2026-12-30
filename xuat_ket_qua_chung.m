function xuat_ket_qua_chung(kq, ten_file)
% Ghi ket qua cua MOT bo phan theo dinh dang chung cua toan UAV (dung chung cho moi bo phan dang dam)
%   <ten_file>.txt : bang thong so dam tuong duong (2 dong tieu de: ten cot, don vi)
%   <ten_file>.mat : struct kq (bang thong so + tan so, dang dao dong, chuyen vi tinh)
% Quy uoc day du: "6. phan tich tong the UAV/QUY_UOC_KET_QUA.md"
%
% He truc chung (CATIA): X ve phia duoi, Y sang phai, Z len tren. Don vi SI.
% He truc mat cat: truc 1 = kq.truc(1,:) doc dam, truc 2, 3 = kq.truc(2:3,:) (viet trong he chung)
% Cac truong bat buoc:
%   ten, truc (3x3), bang (n x 21), f (nm x 1, Hz)
%   mode (n x 6 x nm), tinh (n x 6 x nc): [UX UY UZ RX RY RZ] tai tam cat S, he chung
%   ten_tinh (1 x nc), nut_ngam (chi so cac nut ngam khi tinh f, mode, tinh)
kq.cot = {'s','X_N','Y_N','Z_N','X_S','Y_S','Z_S','X_C','Y_C','Z_C', ...
    'EA','EI2','EI3','EI23','GJ','GA2','GA3','m','J1','J2','J3'};
kq.don_vi = [repmat({'(m)'},1,10) {'(N)','(N.m^2)','(N.m^2)','(N.m^2)','(N.m^2)','(N)','(N)', ...
    '(kg/m)','(kg.m)','(kg.m)','(kg.m)'}];
kq.bac_tu_do = {'UX','UY','UZ','RX','RY','RZ'};
kq.loai = 'dam';
[n, nc] = size(kq.bang);
B = kq.bang; col = @(t) B(:, strcmp(kq.cot, t));

% Kiem tra truoc khi ghi
assert(nc == numel(kq.cot), 'bang phai co %d cot', numel(kq.cot));
assert(~any(isnan(B(:))), 'bang co NaN');
assert(norm(kq.truc*kq.truc' - eye(3)) < 1e-9 && det(kq.truc) > 0, 'truc phai truc chuan, tam dien thuan');
assert(all(diff(col('s')) > 0), 's phai tang dan');
for t = {'EA','EI2','EI3','GJ','GA2','GA3','m','J1','J2','J3'}
    assert(all(col(t{1}) > 0), '%s phai > 0', t{1});
end
assert(all(col('EI2').*col('EI3') > col('EI23').^2), 'EI2*EI3 phai > EI23^2');
assert(size(kq.mode,1) == n && size(kq.mode,2) == 6 && size(kq.mode,3) == numel(kq.f), 'mode sai kich thuoc');
assert(size(kq.tinh,1) == n && size(kq.tinh,2) == 6 && size(kq.tinh,3) == numel(kq.ten_tinh), 'tinh sai kich thuoc');

% Khoi luong, trong tam (hinh thang)
kq.khoi_luong = trapz(col('s'), col('m'));
kq.trong_tam = trapz(col('s'), col('m').*[col('X_C') col('Y_C') col('Z_C')])/kq.khoi_luong;

fid = fopen([ten_file '.txt'], 'w');
fprintf(fid, [repmat('%14s ', 1, nc-1) '%14s\n'], kq.cot{:});
fprintf(fid, [repmat('%14s ', 1, nc-1) '%14s\n'], kq.don_vi{:});
fprintf(fid, [repmat('%14.6e ', 1, nc-1) '%14.6e\n'], B');
fclose(fid);
save([ten_file '.mat'], 'kq');
fprintf('Da ghi %s.txt va .mat: %d tram, %.3f kg, trong tam [%.4f %.4f %.4f] m\n', ...
    ten_file, n, kq.khoi_luong, kq.trong_tam);
end
