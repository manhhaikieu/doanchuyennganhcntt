# VNPay Integration Guide

## Bước 1: Đăng ký VNPay Merchant Account

1. Truy cập: https://sandbox.vnpayment.vn/merchantv2/
2. Đăng ký tài khoản Sandbox (miễn phí để test)
3. Sau khi đăng ký, lấy thông tin:
   - `vnp_TmnCode`: Mã website/merchant
   - `vnp_HashSecret`: Key bí mật để mã hóa
   - `vnp_Url`: https://sandbox.vnpayment.vn/paymentv2/vpcpay.html
   - `vnp_ReturnUrl`: URL callback sau khi thanh toán

## Bước 2: Thêm vào .env

```
VNPAY_TMN_CODE=your_tmn_code
VNPAY_HASH_SECRET=your_hash_secret
VNPAY_URL=https://sandbox.vnpayment.vn/paymentv2/vpcpay.html
VNPAY_RETURN_URL=http://localhost:4000/api/vnpay/callback
```

## Bước 3: Test Cards (Sandbox)

**Thẻ nội địa:**
- Số thẻ: 9704198526191432198
- Tên chủ thẻ: NGUYEN VAN A
- Ngày phát hành: 07/15
- Mật khẩu OTP: 123456

**Thẻ quốc tế:**
- Số thẻ: 4456530000001005
- Tên: NGUYEN VAN A
- Exp: 12/25
- CVV: 123

## Bước 4: Production

Khi đã test xong sandbox, đăng ký merchant thật tại:
https://vnpay.vn/dang-ky-merchant

Thay đổi URL production:
- `vnp_Url`: https://vnpay.vn/paymentv2/vpcpay.html

## Tài liệu API

- Document: https://sandbox.vnpayment.vn/apis/docs/
- Support: https://vnpay.vn/ho-tro
