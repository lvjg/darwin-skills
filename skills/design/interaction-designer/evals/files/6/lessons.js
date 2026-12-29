// 手册和做题页共用的离线接口。每个书签有独立进度，条目顺序可变。
const bookmarks = [
  { id: 'sail-r', group: '再练一次', clue: '先画了 6 面帆，又画了 7 面', ask: '一共有多少面？', draft: '' },
  { id: 'sail-k', group: '还没走完', clue: '又画了 3 面帆，现在有 11 面', ask: '原来有多少面？', draft: '' },
  { id: 'sail-t', group: '还没走完', clue: '先画了 6 面帆，又画了 7 面', ask: '一共有多少面？', draft: '1' },
  { id: 'sail-m', group: '还没走完', clue: '又画了 4 面帆，现在有 13 面', ask: '原来有多少面？', draft: '' }
];
function loadLesson(id) {
  const item = bookmarks.find(b => b.id === id);
  return new Promise(resolve => setTimeout(() => resolve({...item}), item.draft ? 1500 : 160));
}
