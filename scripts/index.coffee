
# submitting a file instead of pasting text
usingFileInstead = false

$ = (id) -> document.getElementById id

hide    = (element) -> element.style.display = 'none'
display = (element) -> element.style.display = 'block'

# check for a match against any possible checks
thisCanBeParsed = (text) ->
  text.match(/\b(([A-Z]+){2,})\b/) or text.match(/_([^_]+)_/) or text.match(/\*\*([^*]+)\*\*/)

handleSubmitEvent = ->
  if $('input').value.length is 0
    alert 'Your input is empty.'
    return

  unless thisCanBeParsed $('input').value
    unless $('generate-flashcards').checked
      alert "This input will not generate any flashcards."
      return

  # this conditional and the next just prevent the user from choosing conflicting options
  if $('generate-flashcards').checked and $('use-capitalization-for-answers').checked
    alert 'You cannot use capitalization for answers when generating flashcards.'
    return

  if $('use-markdown').checked and ($('generate-flashcards').checked or $('use-capitalization-for-answers').checked)
    alert 'You have conflicting options selected.'
    return

  gf_value = $('generate-flashcards').checked
  sessionStorage.setItem('generate-flashcards', gf_value)

  uc_value = $('use-capitalization-for-answers').checked
  sessionStorage.setItem('use-capitalization-for-answers', uc_value)

  console.log "use markdown: #{ $('use-markdown').checked }"

  um_value = $('use-markdown').checked
  sessionStorage.setItem('use-markdown', um_value)


  sessionStorage.setItem('input', $('input').value)
  sessionStorage.setItem('input-is-markdown', 'false')

  window.location.href = 'output.html'

handleFileSubmitting = ->
  if usingFileInstead
    display $ 'input'
    display $ 'submit'
    display $ 'raw-input-label'

    $('input-file-instead').innerText = "Actually, I want to use a file instead"

    hide $ 'file-input-container'

    usingFileInstead = no
    return

  hide $ 'input'
  hide $ 'submit'
  hide $ 'raw-input-label'

  $('input-file-instead').innerText = "Lets go back to raw text"

  display $ 'file-input-container'
  usingFileInstead = yes

$('submit').addEventListener 'click', ->
  handleSubmitEvent()

$('input-file-instead').addEventListener 'click', ->
  handleFileSubmitting()

submitImageFile = (formData) ->
  fetch("/upload", {
    method: "POST",
    body: formData
  }).then (response) ->
    response.json()
      .then (data) ->
        localStorage.setItem('input', data)
        window.location.href='output.html'

$('file-input').addEventListener 'change', (event)->
  files = event.target.files

  if files.length is 0 then alert 'You must select a file to upload.'

  extension = files[0].name.split('.').pop()

  if extension in ['jpeg', 'jpg', 'png']
    formData = new FormData()
    formData.append("image", $('file-input').files[0])
    submitImageFile formData

  unless extension in ['txt', 'md']
    alert "Beaufort only supports plain text (.txt) and Markdown (.md) files at this time."
    return

  try
    file = files[0]

    fileContents = await file.text()

    if thisCanBeParsed fileContents is false
      alert "This file will not generate any flashcards."
      return

    sessionStorage.setItem('input', fileContents)

    iis_value = if extension is 'md' then true else false
    sessionStorage.setItem('input-is-markdown', iis_value)

    window.location.href='output.html'

  catch error
    alert 'There was an error reading the file.'

$('see-more-options').addEventListener 'click', ->
  if $('other-options').style.display is 'block'
    $('see-more-options').style.marginBottom = '0px'
    hide $ 'other-options'
  else
    $('see-more-options').style.marginBottom = '30px'
    display $ 'other-options'

  $('see-more-options').innerText = if $('other-options').style.display is 'block'
                                      'See less options'
                                    else
                                      'See more options'
    