window.moveTo(0, 0);
window.resizeTo(9999,9999);

setTimeout(function() {

    link = document.querySelector("#registration > div.popup-stretch__content > div > form > div.aligncenter.t1_14.mb10 > span");
    emailField = document.querySelector("#login > div.popup-stretch__content > form > div:nth-child(2) > div > input[type=email]");
    passwordField = document.querySelector("#login > div.popup-stretch__content > form > div:nth-child(3) > div > input[type=password]");
    button = document.querySelector("#login > div.popup-stretch__content > form > div:nth-child(5) > button");

    link.click();
    emailField.value = username;
    passwordField.value = password;
    button.click();

}, 5000);
