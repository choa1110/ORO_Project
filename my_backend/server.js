import express from 'express';
import cors from 'cors';
import bodyParser from 'body-parser';
import bcrypt from 'bcrypt';
import jwt from 'jsonwebtoken';
import pg from 'pg';
import 'dotenv/config';
//import multer from 'multer';

import { S3Client, PutObjectCommand } from "@aws-sdk/client-s3";
import { getSignedUrl } from "@aws-sdk/s3-request-presigner";

const { Pool } = pg;
const app = express();
app.use(cors());
app.use(bodyParser.json());

const s3Client = new S3Client({
  region: "us-east-1",
  credentials: {
    accessKeyId: process.env.AWS_ACCESS_KEY_ID,
    secretAccessKey: process.env.AWS_SECRET_ACCESS_KEY
  }
});

// 이메일 형식 정규식
const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

// 비밀번호 정규식 (최소 8자, 대문자 1개 이상)
const passwordRegex = /^(?=.*[A-Z]).{8,}$/;

const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
  ssl: {
    rejectUnauthorized: false,
  },
});

const SECRET_KEY = "my_secret_key";

app.get('/', (req, res) => {
  res.send('Node.js 서버가 정상 실행 중입니다!');
});

// 회원가입 API
app.post("/register", async (req, res) => {
try{
  const { email, password } = req.body;

  if(!emailRegex.test(email)){
    return res.status(400).json({error : "이메일 형식이 올바르지 않습니다."});
  }
  if (!passwordRegex.test(password)) {
      return res.status(400).json({
        error: "비밀번호는 최소 8자 이상이며, 대문자가 1개 이상 포함되어야 합니다."
      });
  }
  const hashed = await bcrypt.hash(password, 10);  //비밀번호 db로 넘길때 암호화 해주는 부분

   await pool.query("INSERT INTO users (email, password) VALUES ($1, $2)", [email, hashed]);
    res.status(200).json({ message: "회원가입 성공" });
  } catch (err) {
    console.error(err);
    res.status(400).json({ message: "회원가입 실패" });
  }
});

// 로그인 API
app.post("/login", async (req, res) => {
  const { email, password } = req.body;
  try {
    const result = await pool.query("SELECT * FROM users WHERE email=$1", [email]);
    if (result.rows.length === 0) {
      return res.status(400).json({ message: "존재하지 않는 사용자" });
    }

    const user = result.rows[0];
    const match = await bcrypt.compare(password, user.password);
    if (!match) return res.status(401).json({ message: "비밀번호 불일치" });

    const token = jwt.sign({ id: user.id, email: user.email }, SECRET_KEY, { expiresIn: "1h" });
    res.status(200).json({ token });
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: "로그인 에러" });
  }
});

// -------------------------------------------------------
// Pre-Signed URL 발급 엔드포인트 츠가
app.post('/api/s3-upload-url', async (req, res) => {
  const { filename, userId, word } = req.body;

  // S3에 저장될 파일 경로 (Key) 정의: uploads/사용자ID/파일명
  const s3Key = `uploads/${userId}/${filename}`;

  const command = new PutObjectCommand({
    Bucket: "oro-project-temp",
    Key: s3Key,
    ContentType: "audio/m4a",
  });

  try {
    // 유효기간 60초짜리 업로드 URL 생성
    const presignedUrl = await getSignedUrl(s3Client, command, { expiresIn: 60 });

    console.log(`URL 발급 완료: ${s3Key}`);

    res.status(200).json({
      url: presignedUrl,
      key: s3Key
    });
  } catch (error) {
    console.error("URL 생성 실패:", error);
    res.status(500).json({ message: "URL 생성 실패" });
  }
});
// -------------------------------------------------------

// -------------------------------------------------------
// [새 엔드포인트 ] 발음 패턴 수집용
app.post('/analyze-pronunciation', async (req, res) => {
  const { userId, s3Key, word } = req.body;

  console.log('분석 요청 받음:', { userId, s3Key, word });

  if (!s3Key) {
    return res.status(400).json({ message: "파일 경로(s3Key)가 없습니다." });
  }

  // TODO: 여기서 s3Key를 가지고 Whisper 분석 등을 수행하는 로직 연결
  // Python 스크립트 실행 또는 외부 AI API 호출

  res.status(200).json({ message: `분석 요청 성공 (파일: ${s3Key})` });
});

//// [새 엔드포인트 2] 음성 교정용
//app.post('/correct-sentence', upload.single('audio'), (req, res) => {
//  const userId = req.body.userId;
//  const audioFile = req.file;
//
//  console.log('Phase 2 요청 받음:', { userId, audioFile });
//  // TODO: DB에서 userId로 튜닝값 찾고, S3/Whisper로 분석하는 로직 실행
//  res.status(200).json("서버에서 보정된 텍스트입니다.");
//});

// 서버 실행
app.listen(3000, '0.0.0.0', () => {
  console.log("Auth server running on http://localhost:3000");
});
