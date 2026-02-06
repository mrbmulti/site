document.addEventListener('click', e => {
    const star = e.target.closest('.stars span');
    if (!star) return;

    const parent = star.closest('.stars');
    const allStars = parent.querySelectorAll('span');
    const ratingValue = star.dataset.value;

    const originalState = Array.from(allStars).map(s => s.className);

    allStars.forEach(s => {
        s.className =
            parseInt(s.dataset.value) <= parseInt(ratingValue) ? 'active' : '';
    });

    const payload = {
        internal_id: parent.dataset.internal_id,
        dataset: parent.dataset.set,
        rating: ratingValue
    };

    fetch('/update_rating', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload)
    })
    .then(r => {
        if (!r.ok) throw new Error();
        return r.text();  // read as text, works for empty 200
    })
    .catch(() => {
        allStars.forEach((s, i) => {
            s.className = originalState[i];
        });
    });
});


document.addEventListener('click', e => {
    const add = e.target.closest('.add2list');
    if (!add) return;

    fetch('/list_add_song', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
            internal_id: add.dataset.internal_id,
            set: add.dataset.set
        })
    })
    .then(r => {
        if (!r.ok) throw new Error();
        const name = add.closest('.list-item').querySelector('.list-file');
        name.textContent += ' ✓';
    });
});
