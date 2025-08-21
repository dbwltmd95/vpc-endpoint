# VPC Endpoint
| 종류 | 대상 | 특징                                                                                                                    |
| --- | --- |-----------------------------------------------------------------------------------------------------------------------|
| Interface Endpoint | 대부분의 AWS 서비스 | - VPC 안에 ENI(Elastic Network Interface) 생성 <br> - 이 ENI를 통해 트래픽이 서비스와 프라이빗하게 통신 <br>- Gateway Endpoint와 달리 보안 그룹 적용 가능 |
| Gateway Endpoint | S3, DynamoDB | - VPC의 라우팅 테이블(Route Table) 에 AWS 내부 네트워크 경로 추가 <br>- 트래픽은 IGW(NAT, Internet Gateway)로 나가지 않고, AWS 백본 네트워크로 바로 연결됨 |