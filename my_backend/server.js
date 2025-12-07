import express from 'express';
import cors from 'cors';
import bodyParser from 'body-parser';
import bcrypt from 'bcrypt';
import jwt from 'jsonwebtoken';
import pg from 'pg';
import 'dotenv/config';
import multer from 'multer';

const upload = multer({ dest: 'uploads/' }); // 임시 저장 폴더
const { Pool } = pg;
const app = express();
app.use(cors()); // Flutter에서 접근 가능하게
app.use(bodyParser.json());

// 이메일 형식 정규식
const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

// 비밀번호 정규식 (최소 8자, 대문자 1개 이상)
const passwordRegex = /^(?=.*[A-Z]).{8,}$/;

//const pool = new Pool({
//  user: "postgres",
//  host: "localhost",
//  database: "ORO_Project",
//  password: process.env.DB_PASSWORD,
//  port: 5432,
//});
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

// [새 엔드포인트 1] 발음 패턴 수집용
app.post('/analyze-pronunciation', upload.single('audio'), (req, res) => {
  const userId = req.body.userId;
  const word = req.body.word;
  const audioFile = req.file;

  console.log('Phase 1 요청 받음:', { userId, word, audioFile });
  // TODO: 여기서 S3로 업로드하고 Whisper로 분석하는 로직 실행
  res.status(200).json({ message: '분석 요청 성공' });
});

// [새 엔드포인트 2] 음성 교정용
app.post('/correct-sentence', upload.single('audio'), (req, res) => {
  const userId = req.body.userId;
  const audioFile = req.file;

  console.log('Phase 2 요청 받음:', { userId, audioFile });
  // TODO: DB에서 userId로 튜닝값 찾고, S3/Whisper로 분석하는 로직 실행
  res.status(200).json("서버에서 보정된 텍스트입니다.");
});

// 서버 실행
app.listen(3000, '0.0.0.0', () => {x
  console.log("Auth server running on http://localhost:3000");
});
