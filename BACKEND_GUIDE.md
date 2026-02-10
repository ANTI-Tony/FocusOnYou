# FocusOnYou 后端架构指南

## 一、整体架构

```
┌─────────────────────────────────────────────────────────────────────────┐
│                           iOS Client                                      │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐    │
│  │  SwiftUI    │  │  AVFoundation│  │  Vision/ML  │  │  WebRTC     │    │
│  │  界面层     │  │  相机模块    │  │  AI分析(端侧)│  │  实时通信   │    │
│  └─────────────┘  └─────────────┘  └─────────────┘  └─────────────┘    │
└───────────────────────────┬─────────────────────────────────────────────┘
                            │
                   ┌────────┴────────┐
                   │   HTTPS / WSS   │
                   └────────┬────────┘
                            │
┌───────────────────────────┴─────────────────────────────────────────────┐
│                         Backend Services                                  │
│                                                                          │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                    API Gateway (Nginx)                           │   │
│  │                    - 负载均衡                                    │   │
│  │                    - SSL 终止                                    │   │
│  │                    - 限流/鉴权                                   │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                            │                                             │
│  ┌─────────────┬───────────┼───────────┬─────────────┐                  │
│  │             │           │           │             │                  │
│  ▼             ▼           ▼           ▼             ▼                  │
│  ┌──────┐  ┌──────┐  ┌──────────┐  ┌──────┐  ┌──────────┐              │
│  │ Auth │  │ User │  │ Session  │  │ Rank │  │  Photo   │              │
│  │  服务│  │ 服务 │  │   服务   │  │ 服务 │  │   服务   │              │
│  └──────┘  └──────┘  └──────────┘  └──────┘  └──────────┘              │
│      │         │           │           │           │                    │
│      └─────────┴───────────┴───────────┴───────────┘                    │
│                            │                                             │
│  ┌─────────────────────────┴─────────────────────────────────────────┐ │
│  │                        Data Layer                                  │ │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐                │ │
│  │  │  PostgreSQL │  │    Redis    │  │   MinIO/S3  │                │ │
│  │  │  主数据库   │  │  缓存/排行榜 │  │  对象存储   │                │ │
│  │  └─────────────┘  └─────────────┘  └─────────────┘                │ │
│  └───────────────────────────────────────────────────────────────────┘ │
│                                                                          │
│  ┌───────────────────────────────────────────────────────────────────┐ │
│  │                     Signaling Service (独立)                       │ │
│  │                     Node.js + WebSocket                            │ │
│  │                     用于 WebRTC 信令交换                            │ │
│  └───────────────────────────────────────────────────────────────────┘ │
│                                                                          │
│  ┌───────────────────────────────────────────────────────────────────┐ │
│  │                     TURN/STUN Server                               │ │
│  │                     Coturn (NAT穿透/中继)                          │ │
│  └───────────────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────────────┘
```

## 二、后端技术选型

### 推荐方案 A：Spring Boot (Kotlin)
```
优点：
- 生态成熟，企业级支持
- 类型安全，与 Swift 思维相近
- 丰富的中间件支持

技术栈：
- Spring Boot 3.x + Kotlin
- Spring Security + JWT
- Spring Data JPA
- Gradle 构建
```

### 推荐方案 B：Node.js (TypeScript)
```
优点：
- 开发速度快
- 信令服务可复用代码
- 全栈 JavaScript

技术栈：
- NestJS (推荐) 或 Express
- TypeORM / Prisma
- Passport.js (认证)
```

### 推荐方案 C：Go
```
优点：
- 高性能，低延迟
- 并发处理强
- 部署简单

技术栈：
- Gin / Fiber 框架
- GORM
- JWT-Go
```

## 三、数据存储方案

### 1. PostgreSQL (主数据库)

```sql
-- 核心表结构 (参考 PRD)

-- 用户表
CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY,
    uuid UUID UNIQUE NOT NULL DEFAULT gen_random_uuid(),
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    avatar_url VARCHAR(512),
    display_name VARCHAR(100) NOT NULL,
    current_role VARCHAR(20) DEFAULT 'photographer',
    tier_id INTEGER DEFAULT 1 REFERENCES tiers(id),
    total_exp INTEGER DEFAULT 0,
    total_shots_as_photographer INTEGER DEFAULT 0,
    total_shots_as_model INTEGER DEFAULT 0,
    streak_days INTEGER DEFAULT 0,
    couple_binding_id BIGINT REFERENCES couple_bindings(id),
    apple_id VARCHAR(255) UNIQUE,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- 段位表
CREATE TABLE tiers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    name_en VARCHAR(50) NOT NULL,
    min_exp INTEGER NOT NULL,
    icon_url VARCHAR(512) NOT NULL,
    color_hex VARCHAR(7) NOT NULL
);

-- 初始化段位数据
INSERT INTO tiers (name, name_en, min_exp, icon_url, color_hex) VALUES
('快门小白', 'Shutter Newbie', 0, 'tier_1', '#9E9E9E'),
('构图学徒', 'Composition Learner', 500, 'tier_2', '#4CAF50'),
('光影猎手', 'Light Hunter', 1500, 'tier_3', '#2196F3'),
('姿势大师', 'Pose Master', 3500, 'tier_4', '#9C27B0'),
('氛围感摄影师', 'Vibe Photographer', 6000, 'tier_5', '#FF9800'),
('专业指导师', 'Pro Coach', 10000, 'tier_6', '#F44336'),
('宗师', 'Grandmaster', 20000, 'tier_7', '#FFD700');

-- 情侣绑定表
CREATE TABLE couple_bindings (
    id BIGSERIAL PRIMARY KEY,
    user_a_id BIGINT NOT NULL REFERENCES users(id),
    user_b_id BIGINT REFERENCES users(id),
    invite_code VARCHAR(8) UNIQUE NOT NULL,
    status VARCHAR(20) DEFAULT 'pending',
    anniversary DATE,
    total_sessions INTEGER DEFAULT 0,
    total_photos INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT NOW()
);

-- 拍摄会话表
CREATE TABLE photo_sessions (
    id BIGSERIAL PRIMARY KEY,
    room_code VARCHAR(6) UNIQUE NOT NULL,
    photographer_id BIGINT NOT NULL REFERENCES users(id),
    model_id BIGINT REFERENCES users(id),
    mode VARCHAR(20) NOT NULL,
    binding_type VARCHAR(20),
    binding_id BIGINT,
    role_switches INTEGER DEFAULT 0,
    status VARCHAR(20) DEFAULT 'waiting',
    total_photos INTEGER DEFAULT 0,
    avg_score DECIMAL(5,2),
    created_at TIMESTAMP DEFAULT NOW(),
    ended_at TIMESTAMP
);

-- 照片表
CREATE TABLE photos (
    id BIGSERIAL PRIMARY KEY,
    session_id BIGINT NOT NULL REFERENCES photo_sessions(id),
    photographer_id BIGINT NOT NULL REFERENCES users(id),
    model_id BIGINT REFERENCES users(id),
    image_url VARCHAR(512) NOT NULL,
    thumbnail_url VARCHAR(512) NOT NULL,
    pose_score DECIMAL(5,2),
    light_score DECIMAL(5,2),
    composition_score DECIMAL(5,2),
    face_score DECIMAL(5,2),
    total_score DECIMAL(5,2),
    model_rating SMALLINT CHECK(model_rating BETWEEN 1 AND 5),
    exp_earned INTEGER DEFAULT 0,
    is_public BOOLEAN DEFAULT false,
    created_at TIMESTAMP DEFAULT NOW()
);

-- 索引
CREATE INDEX idx_users_tier ON users(tier_id);
CREATE INDEX idx_users_exp ON users(total_exp DESC);
CREATE INDEX idx_sessions_room ON photo_sessions(room_code);
CREATE INDEX idx_photos_session ON photos(session_id);
CREATE INDEX idx_photos_photographer ON photos(photographer_id);
```

### 2. Redis (缓存 + 排行榜)

```
# 数据结构设计

# 1. 房间信息 (Hash)
HSET room:{code} photographer_id "123" model_id "456" status "active"
EXPIRE room:{code} 86400  # 24小时过期

# 2. 全局排行榜 (Sorted Set)
ZADD leaderboard:photographer:weekly {exp} {user_id}
ZREVRANGE leaderboard:photographer:weekly 0 99 WITHSCORES

# 3. 情侣排行榜
ZADD leaderboard:couple:weekly {total_photos} {binding_id}

# 4. 用户缓存 (String + JSON)
SET user:{id} '{"id":1,"name":"xxx","tier":2,...}' EX 3600

# 5. 邀请码缓存 (String, TTL 24h)
SET binding:invite:{code} '{"type":"couple","user_id":123}' EX 86400

# 6. 连续打卡 (String, TTL 48h)
SET user:streak:{uid} "7" EX 172800

# 7. 在线状态 (Set)
SADD online:users {user_id}
EXPIRE online:users 60
```

### 3. MinIO / AWS S3 (对象存储)

```
存储结构：
focusonyou-bucket/
├── avatars/
│   └── {user_id}/avatar.jpg
├── photos/
│   └── {session_id}/
│       ├── {photo_id}.jpg
│       └── {photo_id}_thumb.jpg
├── poses/
│   └── library/
│       ├── standing/
│       ├── sitting/
│       └── ...
└── temp/
    └── uploads/
```

## 四、实时通信 & 延迟优化

### WebRTC 延迟分析

```
典型延迟构成：
┌──────────────────────────────────────────────────────┐
│  采集 (10ms) → 编码 (20-40ms) → 网络 (50-150ms)     │
│  → 解码 (10-20ms) → 渲染 (5-10ms)                   │
│                                                      │
│  总延迟: 95-230ms (理想条件下 100-150ms)             │
└──────────────────────────────────────────────────────┘
```

### 延迟优化方案

```swift
// 1. 使用硬件编码 (H.264 Hardware Encoder)
let videoEncoderSettings = [
    kVTCompressionPropertyKey_RealTime: true,
    kVTCompressionPropertyKey_ProfileLevel: kVTProfileLevel_H264_Main_AutoLevel,
    kVTCompressionPropertyKey_AllowFrameReordering: false,  // 禁用B帧，减少延迟
    kVTCompressionPropertyKey_MaxKeyFrameInterval: 60,
    kVTCompressionPropertyKey_AverageBitRate: 2_000_000,
]

// 2. 视频参数优化
struct VideoConfig {
    static let width = 1280
    static let height = 720
    static let fps = 30
    static let keyframeInterval = 2  // 每2秒一个关键帧
    static let bitrate = 2_000_000   // 2 Mbps
}

// 3. 网络自适应码率 (ABR)
// 根据网络状况动态调整码率
func adaptBitrate(rtt: Int, packetLoss: Double) -> Int {
    if packetLoss > 0.1 || rtt > 300 {
        return 1_000_000  // 降到 1 Mbps
    } else if packetLoss > 0.05 || rtt > 200 {
        return 1_500_000  // 1.5 Mbps
    }
    return 2_000_000  // 正常 2 Mbps
}
```

### TURN 服务器部署 (Coturn)

```yaml
# docker-compose.yml
version: '3.8'
services:
  coturn:
    image: coturn/coturn:latest
    network_mode: host
    volumes:
      - ./turnserver.conf:/etc/coturn/turnserver.conf
    restart: always

# turnserver.conf
listening-port=3478
tls-listening-port=5349
realm=focusonyou.app
server-name=turn.focusonyou.app

# 认证
lt-cred-mech
user=focusonyou:your-secure-password

# 中继配置
relay-ip=YOUR_SERVER_PUBLIC_IP
external-ip=YOUR_SERVER_PUBLIC_IP

# 限制
total-quota=100
bps-capacity=0
stale-nonce=600

# 日志
log-file=/var/log/turnserver.log
```

### 延迟预期

| 网络条件 | 预期延迟 | 用户体验 |
|---------|---------|---------|
| 同城 4G/5G | 80-120ms | 非常流畅 |
| 跨省 WiFi | 120-180ms | 流畅 |
| 跨国 | 200-400ms | 可用，有感知 |

**关键：只要 < 200ms，用户基本无感知延迟**

## 五、信令服务实现 (Node.js)

```javascript
// signaling-server/index.js
const WebSocket = require('ws');
const Redis = require('ioredis');

const wss = new WebSocket.Server({ port: 8080 });
const redis = new Redis();
const rooms = new Map();

wss.on('connection', (ws, req) => {
  const url = new URL(req.url, 'http://localhost');
  const roomCode = url.searchParams.get('room');
  const userId = url.searchParams.get('user');

  // 加入房间
  if (!rooms.has(roomCode)) {
    rooms.set(roomCode, new Map());
  }
  rooms.get(roomCode).set(userId, ws);

  ws.on('message', async (data) => {
    const message = JSON.parse(data);
    const room = rooms.get(roomCode);

    // 转发给房间内其他人
    room.forEach((client, id) => {
      if (id !== userId && client.readyState === WebSocket.OPEN) {
        client.send(JSON.stringify({
          ...message,
          from: userId
        }));
      }
    });

    // 存储房间状态到 Redis
    await redis.hset(`room:${roomCode}`, 'last_activity', Date.now());
  });

  ws.on('close', () => {
    const room = rooms.get(roomCode);
    if (room) {
      room.delete(userId);
      if (room.size === 0) {
        rooms.delete(roomCode);
      }
    }
  });
});

console.log('Signaling server running on port 8080');
```

## 六、部署架构

```
推荐云服务商：
- 国内：阿里云 / 腾讯云
- 海外：AWS / GCP

最小部署配置：
┌─────────────────────────────────────────────────┐
│  1x API Server (2核4G)     - Spring Boot/Node   │
│  1x Signaling Server (1核2G) - Node.js WebSocket│
│  1x TURN Server (2核4G)     - Coturn            │
│  1x Database (2核4G)        - PostgreSQL + Redis│
│  1x Storage                  - MinIO 或 OSS     │
└─────────────────────────────────────────────────┘

估算成本：约 ¥1000-2000/月 (入门配置)
```

## 七、开发路线建议

### Phase 1: MVP (2-3周)
- [ ] 后端基础框架 + 用户认证
- [ ] 信令服务器
- [ ] 基本的 WebRTC 连接
- [ ] 房间创建/加入

### Phase 2: 核心功能 (3-4周)
- [ ] 远程拍照完整流程
- [ ] 端侧 AI 评分
- [ ] 照片存储和历史

### Phase 3: 社交功能 (2-3周)
- [ ] 情侣/亲友绑定
- [ ] 排行榜
- [ ] 段位系统完善

### Phase 4: 优化上线 (2周)
- [ ] 性能优化
- [ ] 延迟优化
- [ ] 测试 & 上架
