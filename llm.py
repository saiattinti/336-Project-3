"""Lazy, shared local Qwen2.5 3B Instruct model (no hosted inference)."""
import os
from pathlib import Path
from threading import RLock

ROOT = Path(__file__).resolve().parent
_model = None
_lock = RLock()

def _generate(prompt, max_tokens):
    global _model
    with _lock:
        if _model is None:
            from llama_cpp import Llama
            path = os.environ.get('MODEL_PATH', str(ROOT / 'model.gguf'))
            if not Path(path).is_file():
                raise RuntimeError('Download model.gguf or set MODEL_PATH to its full path.')
            _model = Llama(model_path=path, n_ctx=8192, n_gpu_layers=int(os.getenv('GPU_LAYERS', '0')), verbose=False, chat_format='chatml')
        response = _model.create_chat_completion(messages=[{'role':'user','content':prompt}], temperature=0, max_tokens=max_tokens)
        return response['choices'][0]['message']['content'].strip()

def generate_sql(question):
    return _generate((ROOT/'prompts/sql.txt').read_text(encoding='utf-8') + '\nQuestion: ' + question, 512)

def summarize(question, sql, table):
    template = (ROOT/'prompts/answer.txt').read_text(encoding='utf-8')
    # Bound context; the full table is still displayed separately.
    excerpt = table[:5000]
    if len(table) > len(excerpt):
        excerpt += '\n[Output excerpt only; do not infer omitted rows.]'
    return _generate(template.format(question=question, sql=sql, table=excerpt), 256)
