
flashcardsContainer = document.getElementById "your-flashcards-container"

addNewDeckButton = document.getElementById "add-deck"

addNewDeckInterface = document.getElementById "add-deck-interface"

saveDeckButton = document.getElementById "save-deck"

foundFlashcards = JSON.parse localStorage.getItem "decks"

printMessage = (message) ->
  h3 = document.createElement "h3"
  h3.className = "psuedoparagraph"
  h3.innerHTML = message
  h3.style.textAlign = "center"
  document.body.appendChild h3

  setTimeout ->
    document.body.removeChild h3
  , 2000

if foundFlashcards is null
  h3 = document.createElement "h3"
  h3.className = "psuedoparagraph"
  h3.innerHTML = "You don't have any saved flashcards yet. But you can add some!"
  flashcardsContainer.appendChild h3
else
  console.log "YEAH, DUDE!"
  for deckName, cards of foundFlashcards
    do (deckName, cards) ->
      h2 = document.createElement "h2"
      h2.innerHTML = deckName
      flashcardsContainer.appendChild h2

      button = document.createElement "button"
      button.innerHTML = "Delete this deck"
      # delete deck when clicked
      button.addEventListener "click", ->
        console.log "go away"
        console.log deckName
        decks = JSON.parse localStorage.getItem "decks"
        delete decks[deckName]
        localStorage.setItem "decks", JSON.stringify decks
        window.location.reload()
      flashcardsContainer.appendChild button

      for card in cards
        question = document.createElement "p"
        question.innerHTML = card.question
        flashcardsContainer.appendChild question

        answer = document.createElement "p"
        question.innerHTML = card.answer
        flashcardsContainer.appendChild answer

handleAddingNewDeck = ->
  if addNewDeckInterface.style.display is "block"
    addNewDeckInterface.style.display = "none"
  else
    addNewDeckInterface.style.display = "block"

saveDeck = ->
  rawInput = document.getElementById "input"

  useCapitalization = document.getElementById "use-capitalization-for-answers"

  useMarkdown = document.getElementById "use-markdown-for-answers"

  if rawInput.value.length is 0
    printMessage "You need to enter a deck name"
    return

  if useCapitalization.checked
    parsedInput = parseWithCapitalization()
  else if  useMarkdown.checked
    parsedInput = parseWithMarkdown()
  else
    parsedInput = parseNormally()

addNewDeckButton.addEventListener "click", ->
  handleAddingNewDeck()

saveDeckButton.addEventListener "click", ->
  saveDeck()
